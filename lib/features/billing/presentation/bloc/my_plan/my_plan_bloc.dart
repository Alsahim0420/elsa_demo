import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/billing_failure.dart';
import '../../../domain/entities/pro_plan.dart';
import '../../../domain/entities/subscription.dart';
import '../../../domain/repositories/billing_repository.dart';
import '../../../domain/services/subscription_rules.dart';
import '../../../domain/usecases/billing_usecases.dart';

part 'my_plan_event.dart';
part 'my_plan_state.dart';

/// Mi plan (PAG-013), Cambiar de plan (PAG-014) y Cancelar la renovación
/// (PAG-015). La suscripción llega sola al cambiar.
class MyPlanBloc extends Bloc<MyPlanEvent, MyPlanState> {
  MyPlanBloc({
    required WatchSubscription watch,
    required this._getSubscription,
    required this._getPlans,
    required this._changePlan,
    required this._cancelRenewal,
    Clock? now,
  }) : _now = now ?? DateTime.now,
       super(const MyPlanState()) {
    on<MyPlanStarted>(_onStarted);
    on<_Changed>((e, emit) => emit(_with(e.subscription)));
    on<MyPlanChangePlanSelected>(
      (e, emit) => emit(
        state.copyWith(selectedPlanId: () => e.planId, failure: () => null),
      ),
    );
    on<MyPlanChangePlanAuthorized>(
      (e, emit) => emit(state.copyWith(authorized: e.value)),
    );
    on<MyPlanChangePlanSubmitted>(_onChangePlan);
    on<MyPlanCancelConfirmed>(_onCancel);
    _subscription = watch().listen((s) => add(_Changed(s.subscription)));
    final current = watch.current?.subscription;
    if (current != null) add(_Changed(current));
  }

  final GetSubscription _getSubscription;
  final GetPlans _getPlans;
  final ChangePlan _changePlan;
  final CancelRenewal _cancelRenewal;
  final Clock _now;
  late final StreamSubscription<BillingSnapshot> _subscription;

  MyPlanState _with(Subscription s) {
    final now = _now();
    return state.copyWith(
      status: MyPlanStatus.ready,
      subscription: () => s,
      view: SubscriptionRules.view(s, now),
      daysLeft: SubscriptionRules.daysLeft(s, now),
      canCancel: SubscriptionRules.canCancel(s, now),
      canChangePlan: SubscriptionRules.canChangePlan(s, now),
    );
  }

  Future<void> _onStarted(MyPlanStarted e, Emitter<MyPlanState> emit) async {
    if (state.subscription == null) {
      emit(state.copyWith(status: MyPlanStatus.loading));
    }
    final results = await (
      _getSubscription(const NoParams()),
      _getPlans(const NoParams()),
    ).wait;
    if (results.$2 case Ok(:final value)) {
      emit(state.copyWith(catalog: () => value));
    }
    if (results.$1 is Err<Subscription> && state.subscription == null) {
      emit(state.copyWith(status: MyPlanStatus.failure));
    }
  }

  Future<void> _onChangePlan(
    MyPlanChangePlanSubmitted e,
    Emitter<MyPlanState> emit,
  ) async {
    final id = state.selectedPlanId;
    if (id == null || state.busy || !state.authorized) return;
    emit(state.copyWith(busy: true, failure: () => null));
    final r = await _changePlan(id);
    switch (r) {
      case Ok():
        emit(
          state.copyWith(
            busy: false,
            doneId: state.doneId + 1,
            done: MyPlanDone.planChanged,
            authorized: false,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            busy: false,
            failure: () => failure is BillingFailure
                ? failure.type
                : BillingFailureType.unknown,
          ),
        );
    }
  }

  Future<void> _onCancel(
    MyPlanCancelConfirmed e,
    Emitter<MyPlanState> emit,
  ) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, failure: () => null));
    final r = await _cancelRenewal(const NoParams());
    switch (r) {
      case Ok():
        emit(
          state.copyWith(
            busy: false,
            doneId: state.doneId + 1,
            done: MyPlanDone.cancelled,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            busy: false,
            failure: () => failure is BillingFailure
                ? failure.type
                : BillingFailureType.unknown,
            doneId: state.doneId + 1,
            done: MyPlanDone.failed,
          ),
        );
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
