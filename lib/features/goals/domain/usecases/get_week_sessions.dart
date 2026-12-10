import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/session.dart';
import '../repositories/goals_repository.dart';

/// Sesiones de esta semana.
class GetWeekSessions extends UseCase<List<PlannedSession>, NoParams> {
  const GetWeekSessions(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<List<PlannedSession>>> call(NoParams params) =>
      _repository.getWeekSessions();
}
