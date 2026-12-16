import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/event.dart';
import '../../../domain/entities/event_failure.dart';
import '../../../domain/entities/event_payment.dart';
import '../../../domain/services/event_capacity.dart';
import '../../../domain/usecases/cancel_event.dart';
import '../../../domain/usecases/device_actions.dart';
import '../../../domain/usecases/join_event.dart';
import '../../../domain/usecases/leave_event.dart';
import '../../../domain/usecases/manage_event.dart';
import '../../../domain/usecases/pay_event.dart';
import '../../../domain/usecases/record_event_activity.dart';
import '../../../domain/usecases/set_event_attendance.dart';

part 'event_actions_event.dart';
part 'event_actions_state.dart';

/// Lo que se hace sobre un evento desde cualquier pantalla (Descubrir, Mis
/// eventos, el detalle, el club). El cambio llega por los cambios del
/// repositorio (optimista); aquí queda el aviso: éxito, o error cuando se
/// revirtió. El pago guarda además cómo quedó (EVT-008).
class EventActionsBloc extends Bloc<EventActionsEvent, EventActionsState> {
  EventActionsBloc({
    required this._join,
    required this._leave,
    required this._attendance,
    required this._pay,
    required this._cancel,
    required this._register,
    required this._remove,
    required this._record,
    required this._maps,
    required this._calendar,
    required this._reminder,
    required this._link,
    required this._share,
  }) : super(const EventActionsState()) {
    on<EventJoinRequested>(
      (e, emit) => _run(emit, _join(e.event), switch (EventCapacity.joinStatus(
        e.event,
      )) {
        RegistrationStatus.waitlisted => EventNotice.waitlisted,
        RegistrationStatus.requested => EventNotice.requested,
        _ => EventNotice.joined,
      }),
    );
    on<EventLeft>((e, emit) => _run(emit, _leave(e.event), EventNotice.left));
    on<EventAttendanceSet>(
      (e, emit) => _run(
        emit,
        _attendance(SetEventAttendanceParams(e.event, e.value)),
        null,
      ),
    );
    on<EventPayRequested>(_onPay);
    on<EventPaymentClosed>(
      (e, emit) => emit(state.copyWith(payment: () => null)),
    );
    on<EventCancelRequested>(
      (e, emit) => _run(
        emit,
        _cancel(CancelEventParams(e.event, e.reason)),
        EventNotice.cancelled,
      ),
    );
    on<EventAttendeeRegistered>(
      (e, emit) => _run(
        emit,
        _register(RegisterAttendeeParams(e.event.id, e.draft)),
        EventNotice.attendeeRegistered,
      ),
    );
    on<EventAttendeeRemoved>(
      (e, emit) => _run(
        emit,
        _remove(RemoveAttendeeParams(e.event.id, e.personId)),
        EventNotice.attendeeRemoved,
      ),
    );
    on<EventActivityRecorded>(
      (e, emit) => _run(emit, _record(e.event), EventNotice.activityRecorded),
    );
    on<EventMapsRequested>((e, emit) => _run(emit, _maps(e.event.place), null));
    on<EventCalendarRequested>(
      (e, emit) => _run(emit, _calendar(e.event), EventNotice.calendarAdded),
    );
    on<EventReminderRequested>(
      (e, emit) => _run(emit, _reminder(e.event), EventNotice.reminderSet),
    );
    on<EventLinkRequested>((e, emit) => _run(emit, _link(e.url), null));
    on<EventShareOutsideRequested>(
      (e, emit) => _run(emit, _share(e.event), null),
    );
  }

  final JoinEvent _join;
  final LeaveEvent _leave;
  final SetEventAttendance _attendance;
  final PayEvent _pay;
  final CancelEvent _cancel;
  final RegisterAttendee _register;
  final RemoveAttendee _remove;
  final RecordEventActivity _record;
  final OpenEventInMaps _maps;
  final ExportEventToCalendar _calendar;
  final ScheduleEventReminder _reminder;
  final OpenEventLink _link;
  final ShareEventOutside _share;

  static EventNotice _notice(Object failure) => switch (failure) {
    EventFailure(:final type) => switch (type) {
      EventFailureType.offline => EventNotice.offline,
      EventFailureType.full => EventNotice.full,
      EventFailureType.closed => EventNotice.closed,
      EventFailureType.forbidden => EventNotice.forbidden,
      EventFailureType.missingData => EventNotice.missingData,
      EventFailureType.unavailable => EventNotice.comingSoon,
      EventFailureType.invalid => EventNotice.invalid,
      _ => EventNotice.actionFailed,
    },
    _ => EventNotice.actionFailed,
  };

  /// [done] `null`: sin aviso de éxito (lo dice la pantalla).
  Future<void> _run(
    Emitter<EventActionsState> emit,
    Future<Result<void>> action,
    EventNotice? done,
  ) async {
    final r = await action;
    if (r is Err<void>) return emit(state.notify(_notice(r.failure)));
    if (done != null) emit(state.notify(done));
  }

  Future<void> _onPay(
    EventPayRequested e,
    Emitter<EventActionsState> emit,
  ) async {
    if (state.paying) return;
    emit(state.copyWith(paying: true, payment: () => null));
    final r = await _pay(e.event);
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            paying: false,
            payment: () => value,
            paymentEventId: e.event.id,
            paymentId: state.paymentId + 1,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(paying: false).notify(_notice(failure)));
    }
  }
}
