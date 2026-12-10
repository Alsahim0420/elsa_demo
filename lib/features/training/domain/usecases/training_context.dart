import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../goals/domain/usecases/get_active_goal.dart';
import '../../../goals/domain/usecases/get_sessions_between.dart';

/// Si hay plan y las sesiones de un rango (vacías sin plan). Lo comparten
/// los casos de uso de Entreno.
Future<Result<(bool, List<PlannedSession>)>> loadPlanSessions(
  GetActiveGoal getActiveGoal,
  GetSessionsBetween getSessionsBetween,
  SessionRange range,
) async {
  final goal = await getActiveGoal(const NoParams());
  switch (goal) {
    case Err(:final failure):
      return Err(failure);
    case Ok(value: null):
      return const Ok((false, <PlannedSession>[]));
    case Ok():
      final sessions = await getSessionsBetween(range);
      return switch (sessions) {
        Err(:final failure) => Err(failure),
        Ok(:final value) => Ok((true, value)),
      };
  }
}

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
