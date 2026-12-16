import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/entitlements.dart';
import '../../../domain/entities/pro_feature.dart';
import '../../../domain/entities/pro_plan.dart';
import '../../../domain/entities/subscription.dart';
import '../../../domain/repositories/billing_repository.dart';
import '../../../domain/services/subscription_rules.dart';
import '../../../domain/usecases/billing_usecases.dart';

part 'entitlements_event.dart';
part 'entitlements_state.dart';

/// Único para toda la app: la suscripción, los derechos y el chip del plan.
/// Lo escuchan las funciones de pago para desbloquearse sin recargar.
class EntitlementsBloc extends Bloc<EntitlementsEvent, EntitlementsState> {
  EntitlementsBloc({
    required WatchSubscription watch,
    required this._getSubscription,
    required this._startTrial,
    required this._getPlans,
    Clock? now,
  }) : _now = now ?? DateTime.now,
       super(const EntitlementsState()) {
    on<EntitlementsStarted>(_onStarted);
    on<_SnapshotChanged>(_onSnapshot);
    on<EntitlementsTrialRequested>(_onTrial);
    final current = watch.current;
    if (current != null) add(_SnapshotChanged(current));
    _subscription = watch().listen((s) => add(_SnapshotChanged(s)));
  }

  final GetSubscription _getSubscription;
  final StartTrial _startTrial;
  final GetPlans _getPlans;
  final Clock _now;
  late final StreamSubscription<BillingSnapshot> _subscription;

  EntitlementsState _from(BillingSnapshot s) {
    final now = _now();
    return state.copyWith(
      status: EntitlementsStatus.ready,
      subscription: () => s.subscription,
      entitlements: EntitlementRules.of(s.subscription, now),
      chip: SubscriptionRules.chip(s.subscription, now),
      trialEnding: SubscriptionRules.trialEnding(s.subscription, now),
      verifying: s.verifying,
    );
  }

  /// En los últimos días de la prueba Inicio ofrece anual o mensual: los
  /// precios llegan del servidor una sola vez.
  Future<void> _onSnapshot(
    _SnapshotChanged e,
    Emitter<EntitlementsState> emit,
  ) async {
    emit(_from(e.snapshot));
    if (!state.trialEnding || state.catalog != null) return;
    final r = await _getPlans(const NoParams());
    if (r case Ok(:final value)) emit(state.copyWith(catalog: () => value));
  }

  /// Con sesión (Inicio) y al volver de comprar.
  Future<void> _onStarted(
    EntitlementsStarted e,
    Emitter<EntitlementsState> emit,
  ) async {
    if (state.status == EntitlementsStatus.initial) {
      emit(state.copyWith(status: EntitlementsStatus.loading));
    }
    final r = await _getSubscription(const NoParams());
    if (r is Err<Subscription> && state.subscription == null) {
      emit(state.copyWith(status: EntitlementsStatus.failure));
    }
  }

  /// «Empezar 14 días gratis» (PAG-003): sin tarjeta.
  Future<void> _onTrial(
    EntitlementsTrialRequested e,
    Emitter<EntitlementsState> emit,
  ) async {
    final r = await _startTrial(const NoParams());
    if (r is Err<void>) {
      emit(state.copyWith(trialErrorId: state.trialErrorId + 1));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
