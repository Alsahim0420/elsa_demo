part of 'race_plan_bloc.dart';

enum RacePlanStatus { loading, ready, failure }

/// Pestañas del plan: tramos con hitos, ritmo de cada km, o todo (con
/// hidratación y nutrición).
enum RacePlanTab { tactics, perKm, all }

/// Acción en curso sobre el plan ya cargado.
enum RacePlanAction { none, regenerating, changingDate, upgrading }

final class RacePlanState {
  const RacePlanState({
    required this.today,
    this.goalId = '',
    this.status = RacePlanStatus.loading,
    this.plan,
    this.tier = SubscriptionTier.free,
    this.tab = RacePlanTab.tactics,
    this.action = RacePlanAction.none,
    this.failure,
  });

  final DateTime today;
  final String goalId;
  final RacePlanStatus status;
  final RacePlan? plan;
  final SubscriptionTier tier;
  final RacePlanTab tab;
  final RacePlanAction action;

  /// Fallo de la carga o de la última acción.
  final Failure? failure;

  bool get isPremium => tier == SubscriptionTier.premium;
  bool get isBusy => action != RacePlanAction.none;

  /// «Carrera mañana».
  bool get raceIsTomorrow => plan?.isTomorrow(today) ?? false;

  RacePlanState copyWith({
    String? goalId,
    RacePlanStatus? status,
    RacePlan? Function()? plan,
    SubscriptionTier? tier,
    RacePlanTab? tab,
    RacePlanAction? action,
    Failure? Function()? failure,
  }) => RacePlanState(
    today: today,
    goalId: goalId ?? this.goalId,
    status: status ?? this.status,
    plan: plan != null ? plan() : this.plan,
    tier: tier ?? this.tier,
    tab: tab ?? this.tab,
    action: action ?? this.action,
    failure: failure != null ? failure() : this.failure,
  );
}
