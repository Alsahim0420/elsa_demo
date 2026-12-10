part of 'race_plan_setup_bloc.dart';

sealed class RacePlanSetupEvent {
  const RacePlanSetupEvent();
}

/// Carga el objetivo y el peso (también «Reintentar»).
final class RacePlanSetupStarted extends RacePlanSetupEvent {
  const RacePlanSetupStarted(this.goalId);
  final String goalId;
}

final class RacePlanSetupWeightChanged extends RacePlanSetupEvent {
  const RacePlanSetupWeightChanged(this.kg);
  final double kg;
}

/// «Subir GPX».
final class RacePlanSetupGpxRequested extends RacePlanSetupEvent {
  const RacePlanSetupGpxRequested();
}

/// «Generar mi plan».
final class RacePlanSetupSubmitted extends RacePlanSetupEvent {
  const RacePlanSetupSubmitted();
}
