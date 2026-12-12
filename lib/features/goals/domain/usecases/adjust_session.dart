import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/session.dart';
import '../repositories/goals_repository.dart';

class AdjustSessionParams {
  const AdjustSessionParams(this.sessionId, this.adjustment);
  final String sessionId;
  final SessionAdjustment adjustment;
}

/// Ajusta una sesión del plan (carga, duración o día) cuando la persona
/// acepta una propuesta del coach. Avisa por `sessionChanges`.
class AdjustSession extends UseCase<PlannedSession, AdjustSessionParams> {
  const AdjustSession(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<PlannedSession>> call(AdjustSessionParams params) =>
      _repository.adjustSession(params.sessionId, params.adjustment);
}
