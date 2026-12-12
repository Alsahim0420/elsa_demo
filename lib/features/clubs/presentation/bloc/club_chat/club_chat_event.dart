part of 'club_chat_bloc.dart';

sealed class ClubChatEvent {
  const ClubChatEvent();
}

/// Abrir, o «Reintentar».
final class ClubChatStarted extends ClubChatEvent {
  const ClubChatStarted(this.clubId);
  final String clubId;
}

final class ClubMessageSent extends ClubChatEvent {
  const ClubMessageSent(this.text);
  final String text;
}

final class ClubMessageRetried extends ClubChatEvent {
  const ClubMessageRetried(this.messageId);
  final String messageId;
}

/// Ya no hago parte del club.
final class _ClubChatLeft extends ClubChatEvent {
  const _ClubChatLeft();
}
