part of 'club_chat_bloc.dart';

enum ClubChatStatus { loading, ready, failure }

enum ClubSendStatus { sent, sending, failed }

final class ClubChatEntry {
  const ClubChatEntry(this.message, {this.status = ClubSendStatus.sent});
  final ClubMessage message;
  final ClubSendStatus status;
}

final class ClubChatState {
  const ClubChatState({
    this.status = ClubChatStatus.loading,
    this.clubId = '',
    this.entries = const [],
    this.left = false,
  });

  final ClubChatStatus status;
  final String clubId;
  final List<ClubChatEntry> entries;

  /// Salí del club: no se puede escribir.
  final bool left;

  ClubChatState copyWith({
    ClubChatStatus? status,
    List<ClubChatEntry>? entries,
    bool? left,
  }) => ClubChatState(
    status: status ?? this.status,
    clubId: clubId,
    entries: entries ?? this.entries,
    left: left ?? this.left,
  );
}
