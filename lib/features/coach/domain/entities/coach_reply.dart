import 'coach_card.dart';
import 'coach_failure.dart';
import 'coach_quota.dart';

/// Lo que llega mientras el coach responde, en orden: [CoachReplyStarted],
/// trozos de texto ([CoachReplyDelta]), quizá sugerencias o una tarjeta, y
/// al final [CoachReplyDone] o [CoachReplyFailed]. El flujo nunca lanza.
sealed class CoachReplyEvent {
  const CoachReplyEvent();
}

final class CoachReplyStarted extends CoachReplyEvent {
  const CoachReplyStarted(this.messageId, this.sentAt);
  final String messageId;
  final DateTime sentAt;
}

final class CoachReplyDelta extends CoachReplyEvent {
  const CoachReplyDelta(this.text);
  final String text;
}

final class CoachReplySuggestions extends CoachReplyEvent {
  const CoachReplySuggestions(this.items);
  final List<String> items;
}

final class CoachReplyCard extends CoachReplyEvent {
  const CoachReplyCard(this.card);
  final CoachCard card;
}

final class CoachReplyDone extends CoachReplyEvent {
  const CoachReplyDone(this.quota);
  final CoachQuota quota;
}

final class CoachReplyFailed extends CoachReplyEvent {
  const CoachReplyFailed(this.failure);
  final CoachFailure failure;
}
