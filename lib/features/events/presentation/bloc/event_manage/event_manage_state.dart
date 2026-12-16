part of 'event_manage_bloc.dart';

enum ManageStatus { loading, ready, failure }

final class EventManageState {
  const EventManageState({
    this.status = ManageStatus.loading,
    this.eventId = '',
    this.event,
    this.payments,
    this.reminders,
  });

  final ManageStatus status;
  final String eventId;
  final Event? event;

  /// `null` si no se pudieron cargar (lo demás sí sirve).
  final EventPayments? payments;
  final ReminderStats? reminders;

  EventManageState copyWith({
    ManageStatus? status,
    Event? event,
    EventPayments? payments,
    ReminderStats? reminders,
  }) => EventManageState(
    status: status ?? this.status,
    eventId: eventId,
    event: event ?? this.event,
    payments: payments ?? this.payments,
    reminders: reminders ?? this.reminders,
  );
}
