import 'app_notification.dart';

/// Lo que cambió en la bandeja. Lo escuchan la hoja abierta y el contador.
sealed class NotificationChange {
  const NotificationChange();
}

/// Llegó una nueva (push con la app abierta o al recargar).
final class NotificationArrived extends NotificationChange {
  const NotificationArrived(this.notification);
  final AppNotification notification;
}

/// Cambió una (leída, respondida, o vuelve tras «Deshacer» o un fallo).
final class NotificationUpdated extends NotificationChange {
  const NotificationUpdated(this.notification);
  final AppNotification notification;
}

final class NotificationRemoved extends NotificationChange {
  const NotificationRemoved(this.id);
  final String id;
}

/// Todas leídas (o se revirtió: [read] en `false` con las que volvieron).
final class NotificationsAllRead extends NotificationChange {
  const NotificationsAllRead({this.restored = const []});

  /// Si «Marcar todas» falló, las que vuelven a no leídas.
  final List<AppNotification> restored;
}
