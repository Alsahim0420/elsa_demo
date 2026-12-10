import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../goals/domain/usecases/get_active_goal.dart';
import '../../../goals/domain/usecases/get_sessions_between.dart';
import '../entities/performance.dart';
import '../entities/training_overview.dart';
import '../entities/week_volume.dart';
import '../entities/zones.dart';
import '../repositories/training_repository.dart';
import 'training_context.dart';

/// Semana que empieza en [weekStart], vista desde [today].
class WeekQuery {
  const WeekQuery({required this.weekStart, required this.today});
  final DateTime weekStart;
  final DateTime today;
}

/// Vista Semana: volumen, balance de cargas (al cierre de la semana o a
/// hoy) y zonas. Una semana futura no trae balance ni zonas.
class GetWeekAnalysis extends UseCase<WeekAnalysis, WeekQuery> {
  const GetWeekAnalysis(
    this._repository,
    this._getActiveGoal,
    this._getSessionsBetween,
  );

  final TrainingRepository _repository;
  final GetActiveGoal _getActiveGoal;
  final GetSessionsBetween _getSessionsBetween;

  @override
  Future<Result<WeekAnalysis>> call(WeekQuery q) async {
    final today = dateOnly(q.today);
    final start = weekStartOf(q.weekStart);
    final plan = await loadPlanSessions(
      _getActiveGoal,
      _getSessionsBetween,
      SessionRange.week(start),
    );
    final (bool, List<PlannedSession>) value;
    switch (plan) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final v):
        value = v;
    }
    final (hasPlan, sessions) = value;
    final volume = WeekVolume(
      weekStart: start,
      today: today,
      sessions: sessions,
    );
    if (volume.isFuture) {
      return Ok(WeekAnalysis(hasPlan: hasPlan, volume: volume));
    }

    final sunday = DateTime(start.year, start.month, start.day + 6);
    final day = sunday.isAfter(today) ? today : sunday;
    final (balance, series, zones) = await (
      _repository.getPerformance(day),
      _repository.getPerformanceSeries(start, day),
      _repository.getWeekZones(start),
    ).wait;
    return switch ((balance, series, zones)) {
      (Err(:final failure), _, _) ||
      (_, Err(:final failure), _) ||
      (_, _, Err(:final failure)) => Err(failure),
      (
        Ok<PerformanceSnapshot>(value: final b),
        Ok<List<PerformancePoint>>(value: final p),
        Ok<WeekZones>(value: final z),
      ) =>
        Ok(
          WeekAnalysis(
            hasPlan: hasPlan,
            volume: volume,
            balance: b,
            balanceSeries: p,
            zones: z,
          ),
        ),
    };
  }
}
