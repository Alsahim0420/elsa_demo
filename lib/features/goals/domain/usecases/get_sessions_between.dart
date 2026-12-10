import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/session.dart';
import '../repositories/goals_repository.dart';

/// Rango de fechas [[from], [to]).
class SessionRange {
  const SessionRange(this.from, this.to);

  /// La semana de 7 días que empieza en [weekStart].
  SessionRange.week(DateTime weekStart)
    : from = weekStart,
      to = DateTime(weekStart.year, weekStart.month, weekStart.day + 7);

  final DateTime from;
  final DateTime to;
}

/// Sesiones del plan en un rango de fechas (semanas pasadas o futuras).
class GetSessionsBetween extends UseCase<List<PlannedSession>, SessionRange> {
  const GetSessionsBetween(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<List<PlannedSession>>> call(SessionRange params) =>
      _repository.getSessionsBetween(params.from, params.to);
}
