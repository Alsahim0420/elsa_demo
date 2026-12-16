part of 'event_check_in_bloc.dart';

sealed class EventCheckInEvent {
  const EventCheckInEvent();
}

/// Abrir (desde un evento, [eventId]) o «Reintentar».
final class CheckInStarted extends EventCheckInEvent {
  const CheckInStarted({this.eventId});
  final String? eventId;
}

final class CheckInEventPicked extends EventCheckInEvent {
  const CheckInEventPicked(this.event);
  final Event event;
}

/// «Buscar por documento o correo».
final class CheckInQueryChanged extends EventCheckInEvent {
  const CheckInQueryChanged(this.query);
  final String query;
}

/// «Leer QR».
final class CheckInScanRequested extends EventCheckInEvent {
  const CheckInScanRequested();
}

/// «Marcar ingreso manual».
final class CheckInManualRequested extends EventCheckInEvent {
  const CheckInManualRequested(this.ticketId);
  final String ticketId;
}

/// «Leer la siguiente».
final class CheckInResultDismissed extends EventCheckInEvent {
  const CheckInResultDismissed();
}
