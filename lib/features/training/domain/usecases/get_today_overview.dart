import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/usecases/get_active_goal.dart';
import '../../../goals/domain/usecases/get_sessions_between.dart';
import '../entities/training_overview.dart';
import '../entities/week_volume.dart';
import '../repositories/training_repository.dart';
import 'training_context.dart';

/// Vista Hoy de [today]: rendimiento, coach, recuperación y sesión de hoy.
class GetTodayOverview extends UseCase<TodayOverview, DateTime> {
  const GetTodayOverview(
    this._repository,
    this._getActiveGoal,
    this._getSessionsBetween,
  );

  final TrainingRepository _repository;
  final GetActiveGoal _getActiveGoal;
  final GetSessionsBetween _getSessionsBetween;

  @override
  Future<Result<TodayOverview>> call(DateTime today) async {
    final day = dateOnly(today);
    final yesterday = DateTime(day.year, day.month, day.day - 1);
    final (plan, performance, previous, coach, recovery) = await (
      loadPlanSessions(
        _getActiveGoal,
        _getSessionsBetween,
        SessionRange.week(weekStartOf(day)),
      ),
      _repository.getPerformance(day),
      _repository.getPerformance(yesterday),
      _repository.getCoachMessage(),
      _repository.getRecovery(),
    ).wait;
    return switch ((plan, performance, previous, coach, recovery)) {
      (Err(:final failure), _, _, _, _) ||
      (_, Err(:final failure), _, _, _) ||
      (_, _, Err(:final failure), _, _) ||
      (_, _, _, Err(:final failure), _) ||
      (_, _, _, _, Err(:final failure)) => Err(failure),
      (
        Ok(value: (final hasPlan, final sessions)),
        Ok(value: final p),
        Ok(value: final y),
        Ok(value: final c),
        Ok(value: final r),
      ) =>
        Ok(
          TodayOverview(
            hasPlan: hasPlan,
            performance: p,
            previousPerformance: y,
            coachMessage: c,
            recovery: r,
            todaySession: sessions
                .where((s) => sameDay(s.date, day))
                .firstOrNull,
          ),
        ),
    };
  }
}
