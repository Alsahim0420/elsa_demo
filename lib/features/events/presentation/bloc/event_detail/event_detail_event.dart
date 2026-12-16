part of 'event_detail_bloc.dart';

sealed class EventDetailEvent {
  const EventDetailEvent();
}

/// Abrir, o «Reintentar».
final class EventDetailStarted extends EventDetailEvent {
  const EventDetailStarted(this.eventId);
  final String eventId;
}

final class EventDetailTabSelected extends EventDetailEvent {
  const EventDetailTabSelected(this.tab);
  final EventTab tab;
}

final class EventParticipantsRetried extends EventDetailEvent {
  const EventParticipantsRetried();
}

final class EventParticipantsMoreRequested extends EventDetailEvent {
  const EventParticipantsMoreRequested();
}

final class _EventDetailChanged extends EventDetailEvent {
  const _EventDetailChanged(this.event);
  final Event event;
}

final class _EventParticipantsChanged extends EventDetailEvent {
  const _EventParticipantsChanged(this.eventId);
  final String eventId;
}
