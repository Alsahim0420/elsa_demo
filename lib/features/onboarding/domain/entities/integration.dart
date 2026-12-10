/// Relojes y apps que se pueden conectar en la pantalla de dispositivo.
enum Integration { garmin, strava, polar, wahoo, hammerhead, appleHealth }

/// Estado de una integración.
enum ConnectionStatus {
  disconnected,
  connected,

  /// La persona negó el permiso del sistema (solo Apple Health).
  denied,
}
