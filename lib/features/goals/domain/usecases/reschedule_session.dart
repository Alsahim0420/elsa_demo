import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/session.dart';
import '../repositories/goals_repository.dart';

class RescheduleSessionParams {
  const RescheduleSessionParams(this.sessionId, this.date);
  final String sessionId;
  final DateTime date;
}

/// «Mover sesión» a otro día de esta semana (solo Premium).
class RescheduleSession
    extends UseCase<PlannedSession, RescheduleSessionParams> {
  const RescheduleSession(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<PlannedSession>> call(RescheduleSessionParams params) =>
      _repository.rescheduleSession(params.sessionId, params.date);
}
