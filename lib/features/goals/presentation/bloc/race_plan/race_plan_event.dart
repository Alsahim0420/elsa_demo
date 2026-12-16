part of 'race_plan_bloc.dart';

sealed class RacePlanEvent {
  const RacePlanEvent();
}

/// Carga el plan y la suscripción (también «Reintentar»).
final class RacePlanStarted extends RacePlanEvent {
  const RacePlanStarted(this.goalId);
  final String goalId;
}

/// «Bloques tácticos» / «Km a km» / «Todo el plan».
final class RacePlanTabChanged extends RacePlanEvent {
  const RacePlanTabChanged(this.tab);
  final RacePlanTab tab;
}

/// «Regenerar mi plan».
final class RacePlanRegeneratePressed extends RacePlanEvent {
  const RacePlanRegeneratePressed();
}

/// «Guardar fecha» en «Cambiar la fecha de la carrera».
final class RacePlanDateSubmitted extends RacePlanEvent {
  const RacePlanDateSubmitted(this.date);
  final DateTime date;
}

/// Cambiaron los derechos (se compró Pro, terminó la prueba…).
final class _EntitlementsChanged extends RacePlanEvent {
  const _EntitlementsChanged(this.entitlements);
  final Entitlements entitlements;
}
