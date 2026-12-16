part of 'notifications_inbox_bloc.dart';

sealed class NotificationsInboxEvent {
  const NotificationsInboxEvent();
}

/// Abrir la bandeja o «Reintentar».
final class InboxStarted extends NotificationsInboxEvent {
  const InboxStarted();
}

final class InboxMoreRequested extends NotificationsInboxEvent {
  const InboxMoreRequested();
}

/// Se tocó una: queda leída (la hoja abre su destino).
final class InboxOpened extends NotificationsInboxEvent {
  const InboxOpened(this.id);
  final String id;
}

final class InboxMarkAllPressed extends NotificationsInboxEvent {
  const InboxMarkAllPressed();
}

final class InboxDeletePressed extends NotificationsInboxEvent {
  const InboxDeletePressed(this.id);
  final String id;
}

final class InboxUndoPressed extends NotificationsInboxEvent {
  const InboxUndoPressed();
}

/// «Aceptar» o «Rechazar».
final class InboxActionPressed extends NotificationsInboxEvent {
  const InboxActionPressed(this.id, {required this.accept});
  final String id;
  final bool accept;
}

final class _InboxChanged extends NotificationsInboxEvent {
  const _InboxChanged(this.change);
  final NotificationChange change;
}
