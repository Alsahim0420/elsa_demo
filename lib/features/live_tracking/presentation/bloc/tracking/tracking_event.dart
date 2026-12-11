part of 'tracking_bloc.dart';

sealed class TrackingEvent {
  const TrackingEvent();
}

final class TrackingStarted extends TrackingEvent {
  const TrackingStarted();
}

final class TrackingContactToggled extends TrackingEvent {
  const TrackingContactToggled(this.contactId);
  final String contactId;
}

final class TrackingOtherNumberChanged extends TrackingEvent {
  const TrackingOtherNumberChanged(this.value);
  final String value;
}

/// «Aceptar».
final class TrackingAcceptPressed extends TrackingEvent {
  const TrackingAcceptPressed();
}

/// «Cerrar el primero» en el modal de seguimiento activo.
final class TrackingReplaceConfirmed extends TrackingEvent {
  const TrackingReplaceConfirmed();
}

/// «Ir a Ajustes» sin el permiso de ubicación.
final class TrackingSettingsRequested extends TrackingEvent {
  const TrackingSettingsRequested();
}

/// «Cortar».
final class TrackingStopPressed extends TrackingEvent {
  const TrackingStopPressed();
}
