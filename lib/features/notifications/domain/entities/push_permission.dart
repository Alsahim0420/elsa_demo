import 'app_notification.dart';

/// Permiso de notificaciones del sistema.
enum PushPermission {
  /// Aún no se pidió.
  notDetermined,
  granted,

  /// Denegado: solo se activa desde los ajustes del teléfono.
  denied,
}

/// Recordatorio que programa el teléfono (sesión de hoy, evento, reto por
/// terminar). Al tocarlo se abre [notification].
class Reminder {
  const Reminder({required this.at, required this.notification});

  final DateTime at;
  final AppNotification notification;

  String get id => notification.id;
  NotificationCategory get category => notification.category;

  Reminder movedTo(DateTime value) =>
      Reminder(at: value, notification: notification);
}
