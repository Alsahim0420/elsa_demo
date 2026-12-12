import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/coach_repository.dart';

/// «Detener»: el backend deja de generar la respuesta en curso.
class CancelCoachReply extends UseCase<void, String> {
  const CancelCoachReply(this._repository);
  final CoachRepository _repository;

  @override
  Future<Result<void>> call(String agentId) async {
    await _repository.cancel(agentId);
    return const Ok(null);
  }
}
