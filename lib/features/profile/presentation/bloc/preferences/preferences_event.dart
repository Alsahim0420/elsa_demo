part of 'preferences_bloc.dart';

sealed class PreferencesEvent {
  const PreferencesEvent();
}

final class PreferencesStarted extends PreferencesEvent {
  const PreferencesStarted();
}

/// Segmentado km / millas.
final class PreferencesUnitChanged extends PreferencesEvent {
  const PreferencesUnitChanged(this.unit);
  final DistanceUnit unit;
}

/// Alguna casilla de «Notificaciones».
final class PreferencesNotificationsChanged extends PreferencesEvent {
  const PreferencesNotificationsChanged(this.value);
  final NotificationPrefs value;
}

/// «Desde» o «Hasta» del horario de silencio (texto «HH:MM»).
final class PreferencesQuietTimeChanged extends PreferencesEvent {
  const PreferencesQuietTimeChanged({this.start, this.end});
  final String? start;
  final String? end;
}

final class PreferencesSubmitted extends PreferencesEvent {
  const PreferencesSubmitted();
}
