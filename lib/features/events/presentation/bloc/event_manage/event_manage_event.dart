part of 'event_manage_bloc.dart';

sealed class EventManageEvent {
  const EventManageEvent();
}

/// Abrir, o «Reintentar».
final class EventManageStarted extends EventManageEvent {
  const EventManageStarted(this.eventId);
  final String eventId;
}

final class _EventManageChanged extends EventManageEvent {
  const _EventManageChanged(this.eventId);
  final String eventId;
}
