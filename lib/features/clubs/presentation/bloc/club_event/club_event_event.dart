part of 'club_event_bloc.dart';

sealed class ClubEventDetailPageEvent {
  const ClubEventDetailPageEvent();
}

/// Abrir, o «Reintentar».
final class ClubEventDetailStarted extends ClubEventDetailPageEvent {
  const ClubEventDetailStarted(this.eventId);
  final String eventId;
}

final class _ClubEventDetailChangedElsewhere extends ClubEventDetailPageEvent {
  const _ClubEventDetailChangedElsewhere(this.change);
  final ClubChange change;
}
