import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/goal_failure.dart';
import '../../domain/entities/race_plan.dart';
import '../../domain/entities/race_route.dart';
import '../../domain/entities/session.dart';
import '../../domain/validators/goal_validators.dart';

/// Textos de los enums, errores y fallos de objetivos.
extension GoalsTexts on AppStrings {
  Map<GoalSport, String> get goalSportOptions => {
    GoalSport.cycling: sportCycling,
    GoalSport.running: sportRunning,
  };

  /// «42K» en running; «120 km» en ciclismo.
  String distanceOf(Goal goal) =>
      goalDistance(goal.distanceKm, running: goal.sport == GoalSport.running);

  String proposedByOf(Goal goal) => switch (goal) {
    Goal(origin: GoalOrigin.official) => proposedByElsa,
    Goal(proposedBy: final String name) => proposedBy(name),
    _ => proposedByYou,
  };

  String originBadge(Goal goal) =>
      goal.origin == GoalOrigin.official ? badgeOfficial : badgeProposed;

  /// «120 km · 2.100 m D+» (sin desnivel si no lo trae).
  String routeSummaryOf(RaceRoute route) => routeSummary(
    km(route.distanceKm),
    route.elevationGainM == null ? null : metersGain(route.elevationGainM!),
  );

  /// Ritmo en running («5:13 /km»); velocidad en ciclismo («26,1 km/h»).
  String paceOrSpeed(GoalSport sport, int secondsPerKm) =>
      sport == GoalSport.running ? pace(secondsPerKm) : speed(secondsPerKm);

  String paceOrSpeedLabel(GoalSport sport) =>
      sport == GoalSport.running ? paceLabel : speedLabel;

  String milestoneText(RaceMilestone m) {
    final fuel = switch (m.fuel) {
      RaceFuel.gel => fuelGel,
      RaceFuel.caffeineGel => fuelCaffeineGel,
    };
    return m.waterMl == null ? fuel : fuelWithWater(fuel, m.waterMl!);
  }

  String sessionTitleOf(PlannedSession s) => sessionTitle(
    s.sport == GoalSport.cycling ? sportCyclingLower : sportRunningLower,
    s.minutes,
  );

  String sessionStatusLabel(SessionStatus status) => switch (status) {
    SessionStatus.planned => sessionPlanned,
    SessionStatus.done => sessionDone,
    SessionStatus.skipped => sessionSkipped,
  };

  String blockName(SessionBlockKind kind) => switch (kind) {
    SessionBlockKind.warmUp => blockWarmUp,
    SessionBlockKind.main => blockMain,
    SessionBlockKind.coolDown => blockCoolDown,
  };

  String modeName(SessionMode mode) => switch (mode) {
    SessionMode.indoor => modeIndoor,
    SessionMode.outdoor => modeOutdoor,
  };

  String? goalError(GoalError? e) => switch (e) {
    null => null,
    GoalError.required => validationRequired,
    GoalError.datePast => validationRacePast,
    GoalError.distanceRange => validationDistanceRange,
    GoalError.timeInvalid => validationTimeInvalid,
    GoalError.elevationRange => validationElevationRange,
    GoalError.weightRange => validationWeightRange(
      GoalValidators.minWeightKg.round(),
      GoalValidators.maxWeightKg.round(),
    ),
    GoalError.dayRequired => validationDayRequired,
  };

  /// Texto de un fallo; `null` si no se muestra (la persona canceló).
  String? goalFailure(Failure? failure) => switch (failure) {
    null || GoalFailure(type: GoalFailureType.cancelled) => null,
    GoalFailure(type: GoalFailureType.alreadyInCatalog) => goalAlreadyInCatalog,
    GoalFailure(type: GoalFailureType.gpxInvalid) => gpxInvalid,
    GoalFailure(type: GoalFailureType.raceNotFound) => raceNotFound,
    GoalFailure(type: GoalFailureType.unsupportedFormat) => unsupportedFormat,
    GoalFailure(type: GoalFailureType.quotaExhausted) => quotaExhausted,
    GoalFailure(type: GoalFailureType.premiumRequired) => premiumMessage,
    GoalFailure(type: GoalFailureType.loadFailed) => goalsLoadFailed,
    _ => goalsSaveFailed,
  };
}
