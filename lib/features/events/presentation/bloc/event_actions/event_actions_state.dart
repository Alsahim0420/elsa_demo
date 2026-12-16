part of 'event_actions_bloc.dart';

enum EventNotice {
  joined,
  waitlisted,
  requested,
  left,
  cancelled,
  attendeeRegistered,
  attendeeRemoved,
  activityRecorded,
  calendarAdded,
  reminderSet,
  offline,
  full,
  closed,
  forbidden,
  missingData,
  invalid,

  /// El teléfono aún no lo hace: «Muy pronto».
  comingSoon,
  actionFailed,
}

final class EventActionsState {
  const EventActionsState({
    this.notice,
    this.noticeId = 0,
    this.paying = false,
    this.payment,
    this.paymentEventId = '',
    this.paymentId = 0,
  });

  final EventNotice? notice;

  /// Sube con cada aviso (para mostrarlo una sola vez).
  final int noticeId;

  /// «Revisando tu pago» (EVT-008).
  final bool paying;
  final PaymentCheck? payment;
  final String paymentEventId;

  /// Sube con cada respuesta del pago.
  final int paymentId;

  EventActionsState copyWith({
    EventNotice? notice,
    int? noticeId,
    bool? paying,
    PaymentCheck? Function()? payment,
    String? paymentEventId,
    int? paymentId,
  }) => EventActionsState(
    notice: notice ?? this.notice,
    noticeId: noticeId ?? this.noticeId,
    paying: paying ?? this.paying,
    payment: payment != null ? payment() : this.payment,
    paymentEventId: paymentEventId ?? this.paymentEventId,
    paymentId: paymentId ?? this.paymentId,
  );

  EventActionsState notify(EventNotice notice) =>
      copyWith(notice: notice, noticeId: noticeId + 1);
}
