part of 'race_plan_setup_bloc.dart';

enum RacePlanSetupStatus { loading, ready, generating, generated, failure }

final class RacePlanSetupState {
  const RacePlanSetupState({
    this.goalId = '',
    this.status = RacePlanSetupStatus.loading,
    this.goal,
    this.weightKg,
    this.gpx,
    this.showErrors = false,
    this.failure,
    this.gpxFailure,
  });

  final String goalId;
  final RacePlanSetupStatus status;
  final Goal? goal;
  final double? weightKg;

  /// GPX subido para este plan.
  final GpxImport? gpx;
  final bool showErrors;
  final Failure? failure;
  final Failure? gpxFailure;

  bool get isGenerating => status == RacePlanSetupStatus.generating;

  /// Recorrido con que se arma: el GPX subido, el del catálogo o ninguno
  /// (patrón del catálogo).
  RaceRoute? get route => gpx?.route ?? goal?.route;

  GoalError? get weightError =>
      showErrors ? GoalValidators.weight(weightKg) : null;

  bool get isValid => GoalValidators.weight(weightKg) == null;

  RacePlanSetupState copyWith({
    String? goalId,
    RacePlanSetupStatus? status,
    Goal? Function()? goal,
    double? Function()? weightKg,
    GpxImport? Function()? gpx,
    bool? showErrors,
    Failure? Function()? failure,
    Failure? Function()? gpxFailure,
  }) => RacePlanSetupState(
    goalId: goalId ?? this.goalId,
    status: status ?? this.status,
    goal: goal != null ? goal() : this.goal,
    weightKg: weightKg != null ? weightKg() : this.weightKg,
    gpx: gpx != null ? gpx() : this.gpx,
    showErrors: showErrors ?? this.showErrors,
    failure: failure != null ? failure() : this.failure,
    gpxFailure: gpxFailure != null ? gpxFailure() : this.gpxFailure,
  );
}
