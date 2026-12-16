part of 'event_actions_bloc.dart';

sealed class EventActionsEvent {
  const EventActionsEvent();
}

/// «Unirse al Evento», «Inscribirme», «Solicitar inscripción» o, lleno,
/// entrar a la lista de espera.
final class EventJoinRequested extends EventActionsEvent {
  const EventJoinRequested(this.event);
  final Event event;
}

/// «Salir del Evento» o de la lista, ya confirmado.
final class EventLeft extends EventActionsEvent {
  const EventLeft(this.event);
  final Event event;
}

/// «Sí, voy | No puedo».
final class EventAttendanceSet extends EventActionsEvent {
  const EventAttendanceSet(this.event, this.value);
  final Event event;
  final EventAttendance value;
}

/// «Pagar evento», «Abrir el pago de nuevo» o «Intentar de nuevo».
final class EventPayRequested extends EventActionsEvent {
  const EventPayRequested(this.event);
  final Event event;
}

/// Se cerró la hoja del pago.
final class EventPaymentClosed extends EventActionsEvent {
  const EventPaymentClosed();
}

/// Cancelar el evento, ya confirmado.
final class EventCancelRequested extends EventActionsEvent {
  const EventCancelRequested(this.event, this.reason);
  final Event event;
  final String reason;
}

/// «Inscribir asistente» (EVT-015).
final class EventAttendeeRegistered extends EventActionsEvent {
  const EventAttendeeRegistered(this.event, this.draft);
  final Event event;
  final AttendeeDraft draft;
}

/// Quitar a un inscrito, ya confirmado.
final class EventAttendeeRemoved extends EventActionsEvent {
  const EventAttendeeRemoved(this.event, this.personId);
  final Event event;
  final String personId;
}

/// «Registrar como actividad».
final class EventActivityRecorded extends EventActionsEvent {
  const EventActivityRecorded(this.event);
  final Event event;
}

final class EventMapsRequested extends EventActionsEvent {
  const EventMapsRequested(this.event);
  final Event event;
}

final class EventCalendarRequested extends EventActionsEvent {
  const EventCalendarRequested(this.event);
  final Event event;
}

final class EventReminderRequested extends EventActionsEvent {
  const EventReminderRequested(this.event);
  final Event event;
}

/// Inscripción externa o fotos.
final class EventLinkRequested extends EventActionsEvent {
  const EventLinkRequested(this.url);
  final String url;
}

final class EventShareOutsideRequested extends EventActionsEvent {
  const EventShareOutsideRequested(this.event);
  final Event event;
}
