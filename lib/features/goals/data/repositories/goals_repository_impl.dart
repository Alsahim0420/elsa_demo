import 'dart:async';

import '../../../../core/error/result.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/goal_failure.dart';
import '../../domain/entities/own_race.dart';
import '../../domain/entities/race_plan.dart';
import '../../domain/entities/race_route.dart';
import '../../domain/entities/ranking.dart';
import '../../domain/entities/session.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/goals_repository.dart';
import '../datasources/goals_athlete_data_source.dart';
import '../datasources/goals_exception.dart';
import '../datasources/goals_remote_data_source.dart';
import '../datasources/gpx_file_source.dart';
import '../datasources/gpx_parser.dart';
import '../models/planned_session_model.dart';
import '../models/race_route_model.dart';

class GoalsRepositoryImpl implements GoalsRepository {
  GoalsRepositoryImpl({
    required this._remote,
    required this._gpxFiles,
    required this._athlete,
  });

  final GoalsRemoteDataSource _remote;
  final GpxFileSource _gpxFiles;
  final GoalsAthleteDataSource _athlete;
  final _changes = StreamController<PlannedSession>.broadcast();

  @override
  Stream<PlannedSession> get sessionChanges => _changes.stream;

  /// Guarda un cambio de sesión y lo publica en [sessionChanges].
  Future<Result<PlannedSession>> _changeSession(
    Future<PlannedSessionModel> Function() action,
  ) async {
    final r = await _save(() async => (await action()).toEntity());
    if (r case Ok(:final value)) _changes.add(value);
    return r;
  }

  /// Traduce la excepción; [fallback] es el fallo genérico de la operación
  /// (cargar o guardar).
  static GoalFailure _toFailure(Object e, GoalFailureType fallback) =>
      GoalFailure(switch (e) {
        GoalsException(code: GoalsException.alreadyInCatalog) =>
          GoalFailureType.alreadyInCatalog,
        GoalsException(code: GoalsException.gpxInvalid) =>
          GoalFailureType.gpxInvalid,
        GoalsException(code: GoalsException.raceNotFound) =>
          GoalFailureType.raceNotFound,
        GoalsException(code: GoalsException.unsupportedFormat) =>
          GoalFailureType.unsupportedFormat,
        GoalsException(code: GoalsException.quotaExhausted) =>
          GoalFailureType.quotaExhausted,
        GoalsException(code: GoalsException.premiumRequired) =>
          GoalFailureType.premiumRequired,
        GoalsException() => fallback,
        _ => GoalFailureType.unknown,
      });

  Future<Result<T>> _run<T>(
    Future<T> Function() action, {
    GoalFailureType fallback = GoalFailureType.loadFailed,
  }) async {
    try {
      return Ok(await action());
    } catch (e) {
      return Err(_toFailure(e, fallback));
    }
  }

  Future<Result<T>> _save<T>(Future<T> Function() action) =>
      _run(action, fallback: GoalFailureType.saveFailed);

  static RaceRouteModel? _model(RaceRoute? r) =>
      r == null ? null : RaceRouteModel.fromEntity(r);

  @override
  Future<Result<List<Goal>>> searchGoals(String query) => _run(
    () async => [
      for (final g in await _remote.searchGoals(query)) g.toEntity(),
    ],
  );

  @override
  Future<Result<Goal>> getGoal(String id) =>
      _run(() async => (await _remote.fetchGoal(id)).toEntity());

  @override
  Future<Result<GoalRanking>> getRanking(String goalId, RankingMetric metric) =>
      _run(() async => (await _remote.fetchRanking(goalId, metric)).toEntity());

  @override
  Future<Result<CurrentPlan?>> getCurrentPlan() => _run(() async {
    final joined = await _remote.fetchJoinedGoal();
    final name = joined?.name ?? _athlete.currentPlanName;
    return name == null ? null : CurrentPlan(name);
  });

  @override
  Future<Result<ActiveGoal?>> getActiveGoal() =>
      _run(() async => (await _remote.fetchActiveGoal())?.toEntity());

  @override
  Future<Result<Goal>> joinGoal(String goalId) =>
      _save(() async => (await _remote.joinGoal(goalId)).toEntity());

  @override
  Future<Result<List<Goal>>> findSimilarGoals(String name) => _run(
    () async => [for (final g in await _remote.findSimilar(name)) g.toEntity()],
  );

  @override
  Future<Result<Goal>> createGoal(NewGoal goal) => _save(
    () async => (await _remote.createGoal(
      name: goal.name,
      date: goal.date,
      distanceKm: goal.distanceKm,
      city: goal.city,
      sport: goal.sport,
      route: _model(goal.route),
    )).toEntity(),
  );

  @override
  Future<Result<GpxImport>> importGpx() async {
    try {
      final file = await _gpxFiles.pick();
      if (file == null) {
        return const Err(GoalFailure(GoalFailureType.cancelled));
      }
      return Ok(GpxParser.parse(file));
    } catch (e) {
      return Err(_toFailure(e, GoalFailureType.gpxInvalid));
    }
  }

  @override
  Future<Result<List<RaceRoute>>> searchRaceRoutes(String raceName) => _run(
    () async => [
      for (final r in await _remote.searchRoutes(raceName)) r.toEntity(),
    ],
  );

  @override
  Future<Result<SavedRace>> saveOwnRace(OwnRace race) => _save(
    () async => (await _remote.saveOwnRace(
      name: race.name,
      date: race.date,
      sport: race.sport,
      distanceKm: race.distanceKm,
      startHour: race.startTime.hour,
      startMinute: race.startTime.minute,
      route: _model(race.route),
      elevationGainM: race.elevationGainM,
    )).toEntity(),
  );

  @override
  Future<Result<RacePlan>> generateRacePlan(RacePlanRequest request) => _save(
    () async => (await _remote.generatePlan(
      goalId: request.goalId,
      weightKg: request.weightKg,
      route: _model(request.route),
    )).toEntity(),
  );

  @override
  Future<Result<RacePlan>> getRacePlan(String goalId) =>
      _run(() async => (await _remote.fetchPlan(goalId)).toEntity());

  @override
  Future<Result<RacePlan>> regenerateRacePlan(String goalId) =>
      _save(() async => (await _remote.regeneratePlan(goalId)).toEntity());

  @override
  Future<Result<RacePlan>> changeRaceDate(String goalId, DateTime date) =>
      _save(
        () async => (await _remote.changeRaceDate(goalId, date)).toEntity(),
      );

  @override
  Future<Result<List<PlannedSession>>> getWeekSessions() => _run(
    () async => [
      for (final s in await _remote.fetchWeekSessions()) s.toEntity(),
    ],
  );

  @override
  Future<Result<List<PlannedSession>>> getSessionsBetween(
    DateTime from,
    DateTime to,
  ) => _run(
    () async => [
      for (final s in await _remote.fetchSessionsBetween(from, to))
        s.toEntity(),
    ],
  );

  @override
  Future<Result<PlannedSession>> skipSession(String id) =>
      _changeSession(() => _remote.skip(id));

  @override
  Future<Result<PlannedSession>> getSession(String id) =>
      _run(() async => (await _remote.fetchSession(id)).toEntity());

  @override
  Future<Result<PlannedSession>> markSessionDone(String id) =>
      _changeSession(() => _remote.markDone(id));

  @override
  Future<Result<PlannedSession>> undoSessionDone(String id) =>
      _changeSession(() => _remote.undoDone(id));

  @override
  Future<Result<PlannedSession>> rescheduleSession(String id, DateTime date) =>
      _changeSession(() => _remote.reschedule(id, date));

  @override
  Future<Result<PlannedSession>> adjustSession(
    String id,
    SessionAdjustment adjustment,
  ) => _changeSession(
    () => _remote.adjust(
      id,
      tss: adjustment.tss,
      minutes: adjustment.minutes,
      date: adjustment.date,
    ),
  );

  @override
  Future<Result<void>> sendSessionToDevice(String id, SessionMode mode) =>
      _save(() => _remote.sendToDevice(id, mode));

  @override
  Future<Result<SubscriptionTier>> getSubscriptionTier() =>
      _run(_remote.fetchTier);

  @override
  Future<Result<SubscriptionTier>> startPremium() =>
      _save(_remote.startPremium);

  @override
  Future<Result<double?>> getAthleteWeight() async => Ok(_athlete.weightKg);
}
