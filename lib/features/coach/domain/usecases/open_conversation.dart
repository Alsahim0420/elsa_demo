import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/coach_conversation.dart';
import '../repositories/coach_repository.dart';

/// Empieza o continúa la conversación con un agente: historial, estilo y
/// cupo de hoy.
class OpenConversation extends UseCase<CoachConversation, String> {
  const OpenConversation(this._repository);
  final CoachRepository _repository;

  @override
  Future<Result<CoachConversation>> call(String agentId) =>
      _repository.openConversation(agentId);
}
