import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/billing_failure.dart';
import '../../../domain/entities/payment.dart';
import '../../../domain/entities/pro_plan.dart';
import '../../../domain/entities/subscription.dart';
import '../../../domain/repositories/billing_repository.dart';
import '../../../domain/services/subscription_rules.dart';
import '../../../domain/usecases/billing_usecases.dart';
import '../../../domain/validators/payment_validators.dart';

part 'checkout_event.dart';
part 'checkout_state.dart';

/// La compra de Pro, de «Elige cómo continuar» al resultado (PAG-006 a
/// PAG-012). Mientras algo está en curso el botón queda deshabilitado y el
/// caso de uso rechaza otra compra: no hay cobros dobles. Tras pagar
/// espera a que el servidor confirme los derechos («verificando»).
class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc({
    required this._getPlans,
    required this._watch,
    required this._applyCode,
    required this._getContracts,
    required this._registerCard,
    required this._requestNequi,
    required this._confirmNequi,
    required this._purchase,
    required this._payExternally,
    required this._verify,
    Clock? now,
  }) : _now = now ?? DateTime.now,
       super(CheckoutState(today: (now ?? DateTime.now)())) {
    on<CheckoutStarted>(_onStarted);
    on<CheckoutRetried>((e, emit) => _load(emit));
    on<CheckoutModeChosen>(
      (e, emit) => emit(state.copyWith(chosen: () => e.mode)),
    );
    on<CheckoutContinued>(_onContinued);
    on<CheckoutBack>(_onBack);
    on<CheckoutPlanSelected>(_onPlanSelected);
    on<CheckoutCodeOpened>((e, emit) => emit(state.copyWith(codeOpen: true)));
    on<CheckoutCodeChanged>(
      (e, emit) => emit(state.copyWith(code: e.code, codeError: false)),
    );
    on<CheckoutCodeApplied>(_onCodeApplied);
    on<CheckoutCodeRemoved>(
      (e, emit) =>
          emit(state.copyWith(quote: () => null, code: '', codeError: false)),
    );
    on<CheckoutMethodTabChanged>(
      (e, emit) => emit(state.copyWith(methodKind: e.kind, showErrors: false)),
    );
    on<CheckoutMethodRequested>(_onMethodRequested);
    on<CheckoutCardChanged>(
      (e, emit) => emit(
        state.copyWith(
          card: CardDetails(
            number: e.number ?? state.card.number,
            holder: e.holder ?? state.card.holder,
            expiry: e.expiry ?? state.card.expiry,
            cvc: e.cvc ?? state.card.cvc,
          ),
        ),
      ),
    );
    on<CheckoutPhoneChanged>((e, emit) => emit(state.copyWith(phone: e.phone)));
    on<CheckoutAcceptChanged>(
      (e, emit) => emit(state.copyWith(accepted: e.value)),
    );
    on<CheckoutAuthorizeChanged>(
      (e, emit) => emit(state.copyWith(authorized: e.value)),
    );
    on<CheckoutNequiChecked>(_onNequiChecked);
  }

  final GetPlans _getPlans;
  final WatchSubscription _watch;
  final ApplyCode _applyCode;
  final GetPaymentContracts _getContracts;
  final RegisterCard _registerCard;
  final RequestNequi _requestNequi;
  final ConfirmNequi _confirmNequi;
  final PurchasePlan _purchase;
  final PayExternally _payExternally;
  final VerifyPurchase _verify;
  final Clock _now;

  CheckoutMode? _startMode;
  String? _startPlan;

  Future<void> _onStarted(
    CheckoutStarted e,
    Emitter<CheckoutState> emit,
  ) async {
    _startMode = e.mode;
    _startPlan = e.planId;
    await _load(emit);
  }

  Future<void> _load(Emitter<CheckoutState> emit) async {
    emit(state.copyWith(status: CheckoutStatus.loading));
    final r = await _getPlans(const NoParams());
    switch (r) {
      case Err():
        emit(state.copyWith(status: CheckoutStatus.failure));
      case Ok(value: final catalog):
        final sub = _watch.current?.subscription;
        final mode = _startMode;
        final first = mode == null || catalog.gateway == PaymentGateway.stripe
            ? (catalog.gateway == PaymentGateway.stripe
                  ? CheckoutStep.plan
                  : CheckoutStep.choose)
            : (mode == CheckoutMode.updateMethod
                  ? CheckoutStep.method
                  : CheckoutStep.plan);
        final defaultPlan =
            _startPlan ??
            sub?.plan?.id ??
            (mode == CheckoutMode.oneTime
                    ? catalog.byPeriod(PlanPeriod.annual)
                    : catalog.byPeriod(PlanPeriod.monthly))
                ?.id ??
            catalog.plans.first.id;
        final canExtend = SubscriptionRules.canExtendTrial(sub, _now());
        emit(
          state.copyWith(
            status: CheckoutStatus.ready,
            catalog: catalog,
            subscription: () => sub,
            mode: mode ?? CheckoutMode.subscribe,
            chosen: () =>
                mode ??
                (canExtend ? CheckoutMode.extendTrial : CheckoutMode.subscribe),
            step: first,
            firstStep: first,
            planId: () =>
                catalog.byId(defaultPlan)?.id ?? catalog.plans.first.id,
            method: () => sub?.method,
          ),
        );
        if (first == CheckoutStep.method) await _loadContracts(emit);
    }
  }

  Future<void> _loadContracts(Emitter<CheckoutState> emit) async {
    if (state.contracts != null) return;
    emit(state.copyWith(contractsStatus: CheckoutStatus.loading));
    final r = await _getContracts(const NoParams());
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            contracts: () => value,
            contractsStatus: CheckoutStatus.ready,
          ),
        );
      case Err():
        emit(state.copyWith(contractsStatus: CheckoutStatus.failure));
    }
  }

  void _onPlanSelected(CheckoutPlanSelected e, Emitter<CheckoutState> emit) {
    if (state.busy) return;
    // El código se cotiza por plan: al cambiar de plan se vuelve a aplicar.
    final keepCode = state.quote?.planId == e.planId;
    emit(
      state.copyWith(
        planId: () => e.planId,
        quote: keepCode ? null : () => null,
        codeError: false,
        authorized: false,
      ),
    );
    if (!keepCode && state.code.isNotEmpty && state.codeOpen) {
      add(const CheckoutCodeApplied());
    }
  }

  Future<void> _onCodeApplied(
    CheckoutCodeApplied e,
    Emitter<CheckoutState> emit,
  ) async {
    final planId = state.planId;
    if (planId == null || state.applyingCode) return;
    emit(state.copyWith(applyingCode: true, codeError: false));
    final r = await _applyCode((state.code, planId));
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            applyingCode: false,
            quote: () => value,
            code: value.code,
          ),
        );
      case Err():
        emit(
          state.copyWith(
            applyingCode: false,
            quote: () => null,
            codeError: true,
          ),
        );
    }
  }

  Future<void> _onMethodRequested(
    CheckoutMethodRequested e,
    Emitter<CheckoutState> emit,
  ) async {
    emit(
      state.copyWith(
        step: CheckoutStep.method,
        outcome: () => null,
        showErrors: false,
        authorized: false,
        method: state.outcome == PurchaseOutcome.declined ? () => null : null,
      ),
    );
    await _loadContracts(emit);
  }

  Future<void> _onContinued(
    CheckoutContinued e,
    Emitter<CheckoutState> emit,
  ) async {
    if (state.busy) return;
    switch (state.step) {
      case CheckoutStep.choose:
        final mode = state.chosen ?? CheckoutMode.subscribe;
        final catalog = state.catalog;
        final defaultPlan = catalog == null
            ? state.planId
            : (mode == CheckoutMode.oneTime
                  ? catalog.byPeriod(PlanPeriod.annual)?.id
                  : catalog.byPeriod(PlanPeriod.monthly)?.id);
        emit(
          state.copyWith(
            mode: mode,
            step: CheckoutStep.plan,
            planId: () => _startPlan ?? defaultPlan ?? state.planId,
          ),
        );
      case CheckoutStep.plan:
        if (state.usd) return _payUsd(emit);
        if (state.freeToday) return _pay(emit);
        if (state.extending) {
          if (state.method == null) {
            return _onMethodRequested(const CheckoutMethodRequested(), emit);
          }
          if (!state.authorized) return;
          return _pay(emit);
        }
        if (state.method != null && state.mode == CheckoutMode.subscribe) {
          emit(state.copyWith(step: CheckoutStep.review));
          return;
        }
        await _onMethodRequested(const CheckoutMethodRequested(), emit);
      case CheckoutStep.method:
        await _submitMethod(emit);
      case CheckoutStep.nequiWaiting:
        await _onNequiChecked(const CheckoutNequiChecked(), emit);
      case CheckoutStep.review:
        if (state.mode == CheckoutMode.subscribe && !state.authorized) return;
        await _pay(emit);
      case CheckoutStep.result:
        break;
    }
  }

  void _onBack(CheckoutBack e, Emitter<CheckoutState> emit) {
    if (state.busy) return;
    final previous = switch (state.step) {
      CheckoutStep.choose || CheckoutStep.result => null,
      CheckoutStep.plan => CheckoutStep.choose,
      CheckoutStep.method =>
        state.mode == CheckoutMode.updateMethod ? null : CheckoutStep.plan,
      CheckoutStep.nequiWaiting => CheckoutStep.method,
      CheckoutStep.review => CheckoutStep.plan,
    };
    if (previous == null) return;
    if (previous.index < state.firstStep.index) return;
    emit(state.copyWith(step: previous, nequi: () => null));
  }

  Future<void> _submitMethod(Emitter<CheckoutState> emit) async {
    if (!state.accepted || state.contracts == null) return;
    if (state.methodKind == PaymentMethodKind.card) {
      if (state.cardErrors.isNotEmpty) {
        emit(state.copyWith(showErrors: true));
        return;
      }
      emit(state.copyWith(busy: true));
      final r = await _registerCard(state.card);
      switch (r) {
        case Ok(:final value):
          // Lo escrito de la tarjeta se borra apenas la pasarela responde.
          emit(
            state.copyWith(
              busy: false,
              method: () => value,
              card: const CardDetails(
                number: '',
                holder: '',
                expiry: '',
                cvc: '',
              ),
              showErrors: false,
            ),
          );
          await _afterMethod(emit);
        case Err(:final failure):
          emit(state.copyWith(busy: false, notice: _notice(failure)));
      }
      return;
    }
    if (state.phoneError != null) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(busy: true));
    final r = await _requestNequi(state.phone);
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            busy: false,
            nequi: () => value,
            step: CheckoutStep.nequiWaiting,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(busy: false, notice: _notice(failure)));
    }
  }

  Future<void> _onNequiChecked(
    CheckoutNequiChecked e,
    Emitter<CheckoutState> emit,
  ) async {
    final request = state.nequi;
    if (request == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final r = await _confirmNequi(request);
    switch (r) {
      case Ok(value: (NequiStatus.approved, final PaymentMethod method)):
        emit(
          state.copyWith(busy: false, method: () => method, nequi: () => null),
        );
        await _afterMethod(emit);
      case Ok(value: (NequiStatus.rejected, _)):
        emit(
          state.copyWith(
            busy: false,
            nequi: () => null,
            step: CheckoutStep.result,
            outcome: () => PurchaseOutcome.cancelled,
          ),
        );
      case Ok():
        emit(state.copyWith(busy: false, notice: CheckoutNotice.nequiPending));
      case Err(:final failure):
        emit(state.copyWith(busy: false, notice: _notice(failure)));
    }
  }

  /// Con el medio inscrito: revisar (suscripción), volver a extender o
  /// pagar ya (pago único y actualizar el medio).
  Future<void> _afterMethod(Emitter<CheckoutState> emit) async {
    switch (state.mode) {
      case CheckoutMode.subscribe:
        emit(state.copyWith(step: CheckoutStep.review));
      case CheckoutMode.extendTrial:
        emit(state.copyWith(step: CheckoutStep.plan));
      case CheckoutMode.oneTime:
        emit(state.copyWith(step: CheckoutStep.review));
      case CheckoutMode.updateMethod:
        await _pay(emit);
    }
  }

  Future<void> _pay(Emitter<CheckoutState> emit) async {
    final planId = state.planId ?? state.subscription?.plan?.id;
    if (planId == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final r = await _purchase(
      PurchaseRequest(
        planId: planId,
        mode: state.mode,
        methodId: state.freeToday ? null : state.method?.id,
        code: state.quote?.planId == planId ? state.quote?.code : null,
      ),
    );
    await _finish(r, emit);
  }

  Future<void> _payUsd(Emitter<CheckoutState> emit) async {
    final planId = state.planId;
    if (planId == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final r = await _payExternally((planId, state.quote?.code));
    await _finish(r, emit);
  }

  Future<void> _finish(
    Result<PurchaseOutcome> r,
    Emitter<CheckoutState> emit,
  ) async {
    switch (r) {
      case Ok(value: final outcome):
        final confirm =
            outcome == PurchaseOutcome.active ||
            outcome == PurchaseOutcome.queued;
        emit(
          state.copyWith(
            busy: confirm,
            step: CheckoutStep.result,
            outcome: () => outcome,
            verifying: confirm,
          ),
        );
        if (!confirm) return;
        await _verify(const NoParams());
        emit(state.copyWith(busy: false, verifying: false));
      case Err(:final failure):
        final type = failure is BillingFailure ? failure.type : null;
        if (type == BillingFailureType.busy) {
          emit(state.copyWith(busy: false));
          return;
        }
        if (type == BillingFailureType.priceChanged) {
          // Se vuelven a pedir los precios y a aceptar.
          final plans = await _getPlans(const NoParams());
          emit(
            state.copyWith(
              busy: false,
              authorized: false,
              catalog: plans is Ok<PlanCatalog> ? plans.value : null,
              notice: CheckoutNotice.priceChanged,
            ),
          );
          return;
        }
        emit(state.copyWith(busy: false, notice: _notice(failure)));
    }
  }

  static CheckoutNotice _notice(Object failure) => switch (failure) {
    BillingFailure(type: BillingFailureType.offline) => CheckoutNotice.offline,
    BillingFailure(type: BillingFailureType.gatewayFailed) =>
      CheckoutNotice.gatewayFailed,
    BillingFailure(type: BillingFailureType.priceChanged) =>
      CheckoutNotice.priceChanged,
    BillingFailure(type: BillingFailureType.samePlan) =>
      CheckoutNotice.samePlan,
    _ => CheckoutNotice.saveFailed,
  };
}
