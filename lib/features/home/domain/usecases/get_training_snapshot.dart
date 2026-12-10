import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/usecases/get_active_goal.dart';
import '../../../goals/domain/usecases/get_week_sessions.dart';
import '../entities/training_snapshot.dart';

/// Cuenta regresiva, sesión de hoy y avance de la semana, con los casos de
/// uso de objetivos. [today] es el día que se muestra.
class GetTrainingSnapshot extends UseCase<TrainingSnapshot, DateTime> {
  const GetTrainingSnapshot(this._getActiveGoal, this._getWeekSessions);

  final GetActiveGoal _getActiveGoal;
  final GetWeekSessions _getWeekSessions;

  @override
  Future<Result<TrainingSnapshot>> call(DateTime today) async {
    final (goal, week) = await (
      _getActiveGoal(const NoParams()),
      _getWeekSessions(const NoParams()),
    ).wait;
    return switch ((goal, week)) {
      (Err(:final failure), _) => Err(failure),
      (_, Err(:final failure)) => Err(failure),
      (Ok(value: final g), Ok(value: final w)) => Ok(
        TrainingSnapshot(
          activeGoal: g,
          todaySession: w
              .where(
                (s) =>
                    s.date.year == today.year &&
                    s.date.month == today.month &&
                    s.date.day == today.day,
              )
              .firstOrNull,
          weekProgress: TrainingSnapshot.weekProgressOf(w),
        ),
      ),
    };
  }
}
