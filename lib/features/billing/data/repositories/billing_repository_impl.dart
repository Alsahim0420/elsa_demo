import 'dart:async';

import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/billing_failure.dart';
import '../../domain/entities/payment.dart';
import '../../domain/entities/pro_plan.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/billing_repository.dart';
import '../datasources/billing_data_sources.dart';
import '../models/billing_models.dart';

/// Guarda la última suscripción para que todas las funciones partan del
/// mismo dato. Nunca da Pro por su cuenta: tras comprar pide al servidor
/// la suscripción y la publica («verificando» mientras tanto). Al cambiar
/// de cuenta se olvida lo de memoria.
class BillingRepositoryImpl implements BillingRepository {
  BillingRepositoryImpl({
    required this._remote,
    required this._external,
    required this._store,
    required this._viewer,
  });

  final BillingRemoteDataSource _remote;
  final ExternalPaymentsDataSource _external;
  final StorePurchasesDataSource _store;
  final PersonRef? Function() _viewer;

  final _changes = StreamController<BillingSnapshot>.broadcast();
  BillingSnapshot? _current;
  String? _owner;

  @override
  Stream<BillingSnapshot> get changes => _changes.stream;

  @override
  BillingSnapshot? get current {
    final me = _viewer();
    if (me == null || me.id != _owner) return null;
    return _current;
  }

  @override
  void clear() {
    _owner = null;
    _current = null;
  }

  PersonRef _me() {
    final me = _viewer();
    if (me == null) {
      throw const BillingFailure(BillingFailureType.notLoaded);
    }
    if (_owner != me.id) {
      _owner = me.id;
      _current = null;
    }
    return me;
  }

  void _publish(Subscription s, {bool verifying = false}) {
    _current = BillingSnapshot(subscription: s, verifying: verifying);
    _changes.add(_current!);
  }

  static BillingFailure _failure(Object e, BillingFailureType fallback) =>
      switch (e) {
        BillingFailure() => e,
        BillingException(:final code) => BillingFailure(switch (code) {
          BillingException.offline => BillingFailureType.offline,
          BillingException.contractsFailed =>
            BillingFailureType.contractsFailed,
          BillingException.invalidCode => BillingFailureType.invalidCode,
          BillingException.giftInvalid => BillingFailureType.giftInvalid,
          BillingException.giftUsed => BillingFailureType.giftUsed,
          BillingException.priceChanged => BillingFailureType.priceChanged,
          BillingException.samePlan => BillingFailureType.samePlan,
          BillingException.gatewayFailed => BillingFailureType.gatewayFailed,
          BillingException.restoreFailed => BillingFailureType.restoreFailed,
          BillingException.busy => BillingFailureType.busy,
          _ => fallback,
        }),
        _ => BillingFailure(fallback),
      };

  Future<Result<T>> _run<T>(
    Future<T> Function(PersonRef me) action, [
    BillingFailureType fallback = BillingFailureType.loadFailed,
  ]) async {
    try {
      return Ok(await action(_me()));
    } catch (e) {
      return Err(_failure(e, fallback));
    }
  }

  Future<Result<T>> _save<T>(Future<T> Function(PersonRef me) action) =>
      _run(action, BillingFailureType.saveFailed);

  Future<Subscription> _reload(PersonRef me) async {
    final s = (await _remote.fetchSubscription(me)).toEntity();
    if (_owner == me.id) _publish(s);
    return s;
  }

  @override
  Future<Result<Subscription>> refresh() => _run(_reload);

  @override
  Future<Result<Subscription>> verifyPurchase() async {
    final before = current?.subscription;
    if (before != null) _publish(before, verifying: true);
    final r = await _run(_reload);
    if (r is Err<Subscription> && before != null) _publish(before);
    return r;
  }

  @override
  Future<Result<PlanCatalog>> getPlans() =>
      _run((me) async => (await _remote.fetchPlans(me)).toEntity());

  @override
  Future<Result<DiscountQuote>> applyCode(String code, String planId) => _run(
    (me) async => (await _remote.quoteCode(code, planId, me)).toEntity(),
    BillingFailureType.invalidCode,
  );

  @override
  Future<Result<PaymentContracts>> getContracts() => _run(
    (me) async => (await _remote.fetchContracts(me)).toEntity(),
    BillingFailureType.contractsFailed,
  );

  @override
  Future<Result<PaymentMethod>> registerCard(CardDetails card) =>
      _save((me) async {
        final token = await _external.tokenizeCard(card);
        final digits = card.number.replaceAll(RegExp(r'\D'), '');
        final label = 'Tarjeta •••• ${digits.substring(digits.length - 4)}';
        return (await _remote.saveMethod(
          token,
          PaymentMethodKind.card,
          label,
          me,
        )).toEntity();
      });

  @override
  Future<Result<NequiRequest>> requestNequi(String phone) =>
      _save((_) => _external.requestNequi(phone));

  @override
  Future<Result<(NequiStatus, PaymentMethod?)>> checkNequi(NequiRequest r) =>
      _save((me) async {
        final (status, token) = await _external.nequiStatus(r);
        if (status != NequiStatus.approved || token == null) {
          return (status, null);
        }
        final m = await _remote.saveMethod(
          token,
          PaymentMethodKind.nequi,
          'Nequi',
          me,
        );
        return (status, m.toEntity());
      });

  @override
  Future<Result<PurchaseOutcome>> payExternally(
    String planId, {
    String? code,
  }) => _run((me) async {
    final ref = await _external.openCheckout(planId, code: code);
    if (ref == null) return PurchaseOutcome.cancelled;
    return _remote.confirmExternal(ref, me);
  }, BillingFailureType.gatewayFailed);

  @override
  Future<Result<bool>> payOrder(String reference, int amount) => _run(
    (_) => _external.openOrderCheckout(reference, amount),
    BillingFailureType.gatewayFailed,
  );

  @override
  Future<Result<PurchaseOutcome>> purchase(PurchaseRequest request) =>
      _save((me) async {
        final outcome = await _remote.purchase(
          PurchaseRequestModel(
            planId: request.planId,
            mode: request.mode,
            methodId: request.methodId,
            code: request.code,
          ),
          me,
        );
        // Pago en validación: se ve en Mi plan e Inicio sin esperar.
        if (outcome == PurchaseOutcome.validating) await _reload(me);
        return outcome;
      });

  Future<Result<void>> _change(Future<void> Function(PersonRef me) action) =>
      _save((me) async {
        await action(me);
        await _reload(me);
      });

  @override
  Future<Result<void>> startTrial() => _change(_remote.startTrial);

  @override
  Future<Result<void>> changePlan(String planId) =>
      _change((me) => _remote.changePlan(planId, me));

  @override
  Future<Result<void>> cancelRenewal() => _change(_remote.cancelRenewal);

  @override
  Future<Result<RestoreOutcome>> restore() => _run((me) async {
    final receipts = await _store.restorePurchases();
    if (receipts.isEmpty) return RestoreOutcome.nothing;
    final restored = await _remote.restore(receipts, me);
    if (!restored) return RestoreOutcome.nothing;
    await _reload(me);
    return RestoreOutcome.restored;
  }, BillingFailureType.restoreFailed);

  @override
  Future<Result<DateTime>> redeemGift(String code) => _run((me) async {
    final until = await _remote.redeemGift(code, me);
    await _reload(me);
    return until;
  }, BillingFailureType.giftInvalid);
}
