import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/event.dart';
import '../../../domain/entities/event_change.dart';
import '../../../domain/entities/event_payment.dart';
import '../../../domain/usecases/get_event.dart';
import '../../../domain/usecases/manage_event.dart';
import '../../../domain/usecases/watch_events.dart';

part 'event_manage_event.dart';
part 'event_manage_state.dart';

/// Gestión del organizador (EVT-014 y 016): pagos, recordatorios e
/// «Inscribir asistente».
class EventManageBloc extends Bloc<EventManageEvent, EventManageState> {
  EventManageBloc({
    required this._getEvent,
    required this._getPayments,
    required this._getReminders,
    required WatchEvents watchEvents,
  }) : super(const EventManageState()) {
    on<EventManageStarted>(_onStarted);
    on<_EventManageChanged>((e, emit) async {
      if (e.eventId == state.eventId && state.status == ManageStatus.ready) {
        await _load(emit, quiet: true);
      }
    });
    _changes = watchEvents().listen((c) {
      if (c is EventParticipantsChanged) add(_EventManageChanged(c.eventId));
    });
  }

  final GetEvent _getEvent;
  final GetEventPayments _getPayments;
  final GetReminderStats _getReminders;
  late final StreamSubscription<EventChange> _changes;

  Future<void> _onStarted(
    EventManageStarted e,
    Emitter<EventManageState> emit,
  ) async {
    emit(EventManageState(eventId: e.eventId));
    await _load(emit);
  }

  Future<void> _load(
    Emitter<EventManageState> emit, {
    bool quiet = false,
  }) async {
    final id = state.eventId;
    final (event, payments, reminders) = await (
      _getEvent(id),
      _getPayments(id),
      _getReminders(id),
    ).wait;
    if (event case Ok(:final value)) {
      emit(
        state.copyWith(
          status: ManageStatus.ready,
          event: value,
          payments: switch (payments) {
            Ok(:final value) => value,
            Err() => null,
          },
          reminders: switch (reminders) {
            Ok(:final value) => value,
            Err() => null,
          },
        ),
      );
    } else if (!quiet) {
      emit(state.copyWith(status: ManageStatus.failure));
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
