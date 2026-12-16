part of 'notifications_bloc.dart';

sealed class NotificationsEvent {
  const NotificationsEvent();
}

/// Al abrir la app: si se abrió tocando una notificación.
final class NotificationsLaunched extends NotificationsEvent {
  const NotificationsLaunched();
}

/// Con sesión (Inicio): contador, permiso y recordatorios.
final class NotificationsStarted extends NotificationsEvent {
  const NotificationsStarted();
}

/// Se abrió una (desde la bandeja, el aviso o el teléfono): queda leída.
/// Va aquí y no en la bandeja porque la hoja se cierra al abrirla.
final class NotificationOpened extends NotificationsEvent {
  const NotificationOpened(this.id);
  final String id;
}

final class _UnreadChanged extends NotificationsEvent {
  const _UnreadChanged(this.count);
  final int count;
}

final class _Arrived extends NotificationsEvent {
  const _Arrived(this.notification);
  final AppNotification notification;
}

final class _Opened extends NotificationsEvent {
  const _Opened(this.notification);
  final AppNotification notification;
}

final class _PrefsChanged extends NotificationsEvent {
  const _PrefsChanged(this.prefs);
  final NotificationPrefs prefs;
}

final class _ActivityDone extends NotificationsEvent {
  const _ActivityDone();
}
