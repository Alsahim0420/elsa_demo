import '../entities/coach_failure.dart';
import '../entities/coach_reply.dart';
import '../repositories/coach_repository.dart';
import '../validators/coach_validators.dart';

/// Envía un mensaje y devuelve la respuesta por partes. Un mensaje vacío o
/// demasiado largo no sale de la app ([CoachFailureType.invalidMessage]).
class SendCoachMessage {
  const SendCoachMessage(this._repository);
  final CoachRepository _repository;

  Stream<CoachReplyEvent> call(CoachSendRequest request) {
    if (CoachValidators.message(request.text) != null) {
      return Stream.value(
        const CoachReplyFailed(CoachFailure(CoachFailureType.invalidMessage)),
      );
    }
    return _repository.send(
      CoachSendRequest(
        agentId: request.agentId,
        messageId: request.messageId,
        text: request.text.trim(),
        origin: request.origin,
        sessionId: request.sessionId,
      ),
    );
  }
}
