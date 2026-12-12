import 'coach_card.dart';

enum CoachRole { user, coach }

enum CoachMessageStatus {
  /// Mensaje de la persona esperando la respuesta.
  sending,

  /// Respuesta del coach llegando por partes.
  streaming,
  done,

  /// No se pudo enviar (se puede reenviar).
  failed,

  /// No se aceptó (sin reenviar).
  rejected,

  /// La persona detuvo la respuesta.
  cancelled,
}

/// Qué trae un mensaje además del texto.
enum CoachContentType { text, suggestions, card }

/// Mensaje de la conversación. El texto del coach es contenido (puede traer
/// `**negrita**` y viñetas «- »), no un texto de la app.
class CoachMessage {
  const CoachMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.sentAt,
    this.status = CoachMessageStatus.done,
    this.suggestions = const [],
    this.card,
  });

  final String id;
  final CoachRole role;
  final String text;
  final DateTime sentAt;
  final CoachMessageStatus status;

  /// Respuestas rápidas que ofrece el coach.
  final List<String> suggestions;
  final CoachCard? card;

  CoachContentType get contentType => card != null
      ? CoachContentType.card
      : suggestions.isNotEmpty
      ? CoachContentType.suggestions
      : CoachContentType.text;

  CoachMessage copyWith({
    String? text,
    CoachMessageStatus? status,
    List<String>? suggestions,
    CoachCard? card,
  }) => CoachMessage(
    id: id,
    role: role,
    text: text ?? this.text,
    sentAt: sentAt,
    status: status ?? this.status,
    suggestions: suggestions ?? this.suggestions,
    card: card ?? this.card,
  );
}
