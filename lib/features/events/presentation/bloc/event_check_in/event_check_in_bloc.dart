import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/event.dart';
import '../../../domain/entities/event_door.dart';
import '../../../domain/entities/event_failure.dart';
import '../../../domain/entities/event_query.dart';
import '../../../domain/entities/event_viewer.dart';
import '../../../domain/services/event_permissions.dart';
import '../../../domain/usecases/device_actions.dart';
import '../../../domain/usecases/get_event_viewer.dart';
import '../../../domain/usecases/get_events.dart';
import '../../../domain/usecases/tickets.dart';

part 'event_check_in_event.dart';
part 'event_check_in_state.dart';

/// «Validar entradas» (EVT-026): elegir el evento de hoy, leer el QR (o
/// buscar a la persona sin QR) y ver el resultado. Sin señal valida con la
/// lista guardada.
class EventCheckInBloc extends Bloc<EventCheckInEvent, EventCheckInState> {
  EventCheckInBloc({
    required this._getEvents,
    required this._getViewer,
    required this._getDoor,
    required this._checkIn,
    required this._scan,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const EventCheckInState()) {
    on<CheckInStarted>(_onStarted);
    on<CheckInEventPicked>(_onPicked);
    on<CheckInQueryChanged>((e, emit) => emit(state.copyWith(query: e.query)));
    on<CheckInScanRequested>(_onScan);
    on<CheckInManualRequested>((e, emit) => _validate(emit, e.ticketId));
    on<CheckInResultDismissed>(
      (e, emit) => emit(state.copyWith(result: () => null)),
    );
  }

  final GetEvents _getEvents;
  final GetEventViewer _getViewer;
  final GetDoor _getDoor;
  final CheckIn _checkIn;
  final ScanTicket _scan;
  final DateTime Function() _now;

  Future<void> _onStarted(
    CheckInStarted e,
    Emitter<EventCheckInState> emit,
  ) async {
    emit(const EventCheckInState());
    final viewer = switch (await _getViewer(const NoParams())) {
      Ok(:final value) => value,
      Err() => const EventViewer(),
    };
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    // Los de hoy en los que puedo validar.
    final r = await _getEvents(
      EventsQuery(
        EventFilter(
          from: today.subtract(const Duration(days: 1)),
          to: today.add(const Duration(days: 1)),
        ),
      ),
    );
    switch (r) {
      case Ok(:final value):
        final events = [
          for (final x in value.items)
            if (EventPermissions.can(
              x,
              EventAction.checkIn,
              viewer: viewer,
              now: now,
            ))
              x,
        ];
        emit(state.copyWith(status: CheckInStatus.picking, events: events));
        final pick = e.eventId == null
            ? (events.length == 1 ? events.single : null)
            : events.where((x) => x.id == e.eventId).firstOrNull;
        if (pick != null) add(CheckInEventPicked(pick));
      case Err():
        emit(state.copyWith(status: CheckInStatus.failure));
    }
  }

  Future<void> _onPicked(
    CheckInEventPicked e,
    Emitter<EventCheckInState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CheckInStatus.loadingDoor,
        event: () => e.event,
        result: () => null,
        query: '',
      ),
    );
    switch (await _getDoor(e.event.id)) {
      case Ok(:final value):
        emit(state.copyWith(status: CheckInStatus.door, door: () => value));
      case Err():
        emit(state.copyWith(status: CheckInStatus.failure));
    }
  }

  Future<void> _onScan(
    CheckInScanRequested e,
    Emitter<EventCheckInState> emit,
  ) async {
    switch (await _scan(const NoParams())) {
      case Ok(:final value):
        await _validate(emit, value);
      case Err():
        emit(state.copyWith(scanUnavailableId: state.scanUnavailableId + 1));
    }
  }

  Future<void> _validate(Emitter<EventCheckInState> emit, String code) async {
    final event = state.event;
    if (event == null || state.validating) return;
    emit(state.copyWith(validating: true));
    final r = await _checkIn(CheckInParams(event.id, code));
    switch (r) {
      case Ok(:final value):
        final door = state.door;
        final a = value.attendee;
        emit(
          state.copyWith(
            validating: false,
            result: () => value,
            door: () => door == null || a == null
                ? door
                : DoorList(
                    eventId: door.eventId,
                    offline: door.offline,
                    attendees: [
                      for (final x in door.attendees)
                        x.ticketId == a.ticketId ? a : x,
                    ],
                  ),
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            validating: false,
            failure: () => failure is EventFailure ? failure : null,
            failedId: state.failedId + 1,
          ),
        );
    }
  }
}
