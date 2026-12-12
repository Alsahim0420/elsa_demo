import '../../../../core/error/result.dart';
import '../entities/coach_agent.dart';
import '../entities/coach_conversation.dart';
import '../entities/coach_message.dart';
import '../entities/coach_reply.dart';
import '../entities/plan_adjustment.dart';

/// Mensaje que se envía (o se reenvía con el mismo [messageId]).
class CoachSendRequest {
  const CoachSendRequest({
    required this.agentId,
    required this.messageId,
    required this.text,
    this.origin = CoachOrigin.tab,
    this.sessionId,
  });

  final String agentId;

  /// Id del mensaje de la persona (lo pone la app).
  final String messageId;
  final String text;
  final CoachOrigin origin;
  final String? sessionId;
}

/// Coach IA. El modelo vive en el backend: aquí no hay claves ni SDKs.
abstract interface class CoachRepository {
  Future<Result<List<CoachAgent>>> getTeam();

  Future<Result<CoachConversation>> openConversation(String agentId);

  /// Guarda el estilo y devuelve el saludo del coach.
  Future<Result<CoachMessage>> chooseStyle(String agentId, CoachStyle style);

  /// Respuesta por partes. Los errores llegan como [CoachReplyFailed].
  Stream<CoachReplyEvent> send(CoachSendRequest request);

  /// Pide al backend que deje de generar la respuesta en curso.
  Future<void> cancel(String agentId);

  /// Guarda que la propuesta se aplicó o se rechazó.
  Future<Result<void>> recordProposal(
    String agentId,
    String proposalId,
    ProposalStatus status,
  );

  Future<Result<void>> clearHistory(String agentId);
}
