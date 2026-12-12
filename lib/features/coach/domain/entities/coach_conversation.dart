import 'coach_agent.dart';
import 'coach_message.dart';
import 'coach_quota.dart';

/// Conversación con un agente: historial, estilo elegido y cupo de hoy.
class CoachConversation {
  const CoachConversation({
    required this.agent,
    required this.messages,
    required this.quota,
    this.style,
  });

  final CoachAgent agent;

  /// `null` la primera vez: se muestra el selector de estilo (COA-005).
  final CoachStyle? style;
  final List<CoachMessage> messages;
  final CoachQuota quota;
}
