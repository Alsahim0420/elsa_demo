import '../../domain/entities/coach_agent.dart';
import '../../domain/entities/plan_adjustment.dart';
import '../models/coach_models.dart';

/// Backend del coach. El modelo de IA vive allí: la app no lleva SDKs de IA
/// ni claves.
///
/// Contrato de [sendMessage]: un flujo de [CoachReplyChunkModel] en este
/// orden (JSON con campos en snake_case):
///
/// 1. `{"type": "started", "message_id": "...", "sent_at": "..."}`
/// 2. `{"type": "delta", "text": "..."}` (uno o más, se concatenan)
/// 3. opcional `{"type": "suggestions", "items": ["...", "..."]}`
/// 4. opcional `{"type": "card", "card": {"type": "proposal" |
///    "session_summary" | "metrics" | "premium_required", ...}}`
/// 5. `{"type": "done", "quota": {"used": 1, "limit": 15, "resets_at": "..."}}`
///
/// Los errores cortan el flujo con [CoachException]: `offline`, `rejected`,
/// `interrupted` (a mitad de respuesta) o `quota_exceeded` (con el cupo).
/// Cancelar la suscripción detiene la respuesta; además se llama a
/// [cancel] para que el backend deje de generar.
abstract interface class CoachRemoteDataSource {
  Future<List<CoachAgentModel>> fetchTeam();

  Future<CoachConversationModel> fetchConversation(
    String agentId, {
    required bool premium,
  });

  /// Guarda el estilo y devuelve el saludo del coach.
  Future<CoachMessageModel> saveStyle(String agentId, CoachStyle style);

  Stream<CoachReplyChunkModel> sendMessage(CoachSendRequestModel request);

  Future<void> cancel(String agentId);

  Future<void> updateProposal(
    String agentId,
    String proposalId,
    ProposalStatus status,
  );

  Future<void> deleteHistory(String agentId);
}
