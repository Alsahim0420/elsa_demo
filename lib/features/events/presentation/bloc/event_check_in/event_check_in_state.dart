part of 'event_check_in_bloc.dart';

enum CheckInStatus { loading, picking, loadingDoor, door, failure }

final class EventCheckInState {
  const EventCheckInState({
    this.status = CheckInStatus.loading,
    this.events = const [],
    this.event,
    this.door,
    this.query = '',
    this.validating = false,
    this.result,
    this.failure,
    this.failedId = 0,
    this.scanUnavailableId = 0,
  });

  final CheckInStatus status;

  /// Los de hoy en los que puedo validar.
  final List<Event> events;
  final Event? event;
  final DoorList? door;
  final String query;
  final bool validating;
  final CheckInResult? result;
  final EventFailure? failure;
  final int failedId;

  /// Sube si no hay cámara para leer el QR (aún sin paquete).
  final int scanUnavailableId;

  List<DoorAttendee> get matches => [
    ...?door?.attendees.where((a) => a.matches(query)),
  ];

  EventCheckInState copyWith({
    CheckInStatus? status,
    List<Event>? events,
    Event? Function()? event,
    DoorList? Function()? door,
    String? query,
    bool? validating,
    CheckInResult? Function()? result,
    EventFailure? Function()? failure,
    int? failedId,
    int? scanUnavailableId,
  }) => EventCheckInState(
    status: status ?? this.status,
    events: events ?? this.events,
    event: event != null ? event() : this.event,
    door: door != null ? door() : this.door,
    query: query ?? this.query,
    validating: validating ?? this.validating,
    result: result != null ? result() : this.result,
    failure: failure != null ? failure() : this.failure,
    failedId: failedId ?? this.failedId,
    scanUnavailableId: scanUnavailableId ?? this.scanUnavailableId,
  );
}
