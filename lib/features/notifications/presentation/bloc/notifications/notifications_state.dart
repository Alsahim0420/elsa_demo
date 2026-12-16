part of 'notifications_bloc.dart';

final class NotificationsState {
  const NotificationsState({
    this.unread = 0,
    this.prefs = const NotificationPrefs(),
    this.alert,
    this.alertId = 0,
    this.opened,
    this.openedId = 0,
    this.offerId = 0,
  });

  /// Sin leer (campana).
  final int unread;
  final NotificationPrefs prefs;

  /// La última que llegó con la app abierta y debe avisarse; cambia
  /// [alertId] cada vez.
  final AppNotification? alert;
  final int alertId;

  /// La última tocada en el teléfono; cambia [openedId] cada vez.
  final AppNotification? opened;
  final int openedId;

  /// Cambia cuando hay que mostrar «Activar notificaciones» (NOT-001).
  final int offerId;

  NotificationsState copyWith({
    int? unread,
    NotificationPrefs? prefs,
    AppNotification? alert,
    int? alertId,
    AppNotification? opened,
    int? openedId,
    int? offerId,
  }) => NotificationsState(
    unread: unread ?? this.unread,
    prefs: prefs ?? this.prefs,
    alert: alert ?? this.alert,
    alertId: alertId ?? this.alertId,
    opened: opened ?? this.opened,
    openedId: openedId ?? this.openedId,
    offerId: offerId ?? this.offerId,
  );
}
