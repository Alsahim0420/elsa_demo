part of 'notification_permission_bloc.dart';

sealed class NotificationPermissionEvent {
  const NotificationPermissionEvent();
}

final class PermissionStarted extends NotificationPermissionEvent {
  const PermissionStarted();
}

/// «Activar notificaciones».
final class PermissionRequested extends NotificationPermissionEvent {
  const PermissionRequested();
}
