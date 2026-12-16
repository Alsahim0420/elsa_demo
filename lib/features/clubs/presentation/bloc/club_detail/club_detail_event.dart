part of 'club_detail_bloc.dart';

sealed class ClubDetailEvent {
  const ClubDetailEvent();
}

/// Abrir, o «Reintentar».
final class ClubDetailStarted extends ClubDetailEvent {
  const ClubDetailStarted(this.clubId, {this.section});
  final String clubId;
  final ClubSection? section;
}

final class ClubSectionSelected extends ClubDetailEvent {
  const ClubSectionSelected(this.section);
  final ClubSection section;
}

final class ClubSectionRetried extends ClubDetailEvent {
  const ClubSectionRetried();
}

final class ClubHighlightsMoreRequested extends ClubDetailEvent {
  const ClubHighlightsMoreRequested();
}

final class _ClubDetailChanged extends ClubDetailEvent {
  const _ClubDetailChanged(this.change);
  final ClubChange change;
}

/// Ahora puedo ver más que antes.
final class _ClubDetailUnlocked extends ClubDetailEvent {
  const _ClubDetailUnlocked();
}

final class _ClubEventChanged extends ClubDetailEvent {
  const _ClubEventChanged(this.event);
  final Event event;
}

final class _ClubChallengeChanged extends ClubDetailEvent {
  const _ClubChallengeChanged(this.challenge);
  final Challenge challenge;
}
