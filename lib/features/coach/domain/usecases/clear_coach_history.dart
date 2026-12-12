import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/coach_repository.dart';

/// «Sí, borrar» (COA-008): borra el historial con el agente y sus recuerdos.
class ClearCoachHistory extends UseCase<void, String> {
  const ClearCoachHistory(this._repository);
  final CoachRepository _repository;

  @override
  Future<Result<void>> call(String agentId) =>
      _repository.clearHistory(agentId);
}
