import 'dart:async';

import '../../../../core/domain/cursor_page.dart';
import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_change.dart';
import '../../domain/entities/event_door.dart';
import '../../domain/entities/event_failure.dart';
import '../../domain/entities/event_payment.dart';
import '../../domain/entities/event_query.dart';
import '../../domain/entities/event_ticket.dart';
import '../../domain/entities/event_viewer.dart';
import '../../domain/repositories/events_repository.dart';
import '../../domain/services/event_capacity.dart';
import '../datasources/events_exception.dart';
import '../datasources/events_local_data_source.dart';
import '../datasources/events_remote_data_source.dart';
import '../models/event_models.dart';

/// Guarda lo último que se sabe de cada evento para que los cambios
/// optimistas partan del mismo dato en todas las pantallas. Las entradas y
/// las listas de la puerta se guardan en el teléfono para verlas sin señal;
/// los ingresos validados sin señal se envían con la siguiente carga. Al
/// cambiar de cuenta se olvida lo de memoria.
class EventsRepositoryImpl implements EventsRepository {
  EventsRepositoryImpl({
    required this._remote,
    required this._local,
    required this._viewer,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final EventsRemoteDataSource _remote;
  final EventsLocalDataSource _local;
  final PersonRef? Function() _viewer;
  final DateTime Function() _now;
  final _changes = StreamController<EventChange>.broadcast();

  String? _owner;
  final Map<String, Event> _cache = {};

  /// Con un envío en curso: lo que llegue del servidor no pisa lo local.
  final Set<String> _busy = {};

  /// Ingresos validados sin señal: evento → códigos.
  final Map<String, List<String>> _pendingCheckIns = {};

  @override
  Stream<EventChange> get changes => _changes.stream;

  PersonRef _me() {
    final me = _viewer();
    if (me == null) throw const EventFailure(EventFailureType.notLoaded);
    if (_owner != me.id) {
      _owner = me.id;
      _cache.clear();
      _busy.clear();
      _pendingCheckIns.clear();
    }
    return me;
  }

  static EventFailure _failure(Object e, EventFailureType fallback) =>
      switch (e) {
        EventFailure() => e,
        EventsException(:final code) => EventFailure(switch (code) {
          EventsException.offline => EventFailureType.offline,
          EventsException.notFound => EventFailureType.notFound,
          EventsException.forbidden => EventFailureType.forbidden,
          EventsException.full => EventFailureType.full,
          EventsException.closed => EventFailureType.closed,
          EventsException.planLimit => EventFailureType.planLimit,
          _ => fallback,
        }),
        _ => const EventFailure(EventFailureType.unknown),
      };

  Future<Result<T>> _run<T>(
    Future<T> Function(PersonRef me) action, [
    EventFailureType fallback = EventFailureType.loadFailed,
  ]) async {
    try {
      return Ok(await action(_me()));
    } catch (e) {
      return Err(_failure(e, fallback));
    }
  }

  Future<Result<T>> _save<T>(Future<T> Function(PersonRef me) action) =>
      _run(action, EventFailureType.saveFailed);

  Event _store(EventModel m) {
    if (_busy.contains(m.id) && _cache.containsKey(m.id)) return _cache[m.id]!;
    return _cache[m.id] = m.toEntity();
  }

  List<Event> _storeAll(List<EventModel> all) => [
    for (final m in all) _store(m),
  ];

  void _publish(Event e) {
    _cache[e.id] = e;
    _changes.add(EventUpdated(e));
  }

  /// Aplica [change] ya mismo; si [send] falla vuelve a como estaba. Un
  /// segundo toque mientras hay un envío no hace nada.
  Future<Result<void>> _optimistic(
    String id,
    Event Function(Event e, PersonRef me) change,
    Future<EventModel> Function(PersonRef me) send, {
    bool tickets = false,
  }) async {
    final before = _cache[id];
    if (before == null) {
      return const Err(EventFailure(EventFailureType.notFound));
    }
    final PersonRef me;
    try {
      me = _me();
    } catch (e) {
      return Err(_failure(e, EventFailureType.saveFailed));
    }
    if (!_busy.add(id)) return const Ok(null);
    _publish(change(before, me));
    final r = await _save(send);
    _busy.remove(id);
    switch (r) {
      case Ok(value: final m):
        _publish(_store(m));
        _changes.add(EventParticipantsChanged(id));
        if (tickets) _changes.add(const EventTicketsChanged());
        return const Ok(null);
      case Err(:final failure):
        _publish(before);
        return Err(failure);
    }
  }

  @override
  Future<Result<EventViewer>> getViewer() =>
      _run((_) async => (await _remote.fetchViewer()).toEntity());

  @override
  Future<Result<EventPage>> getEvents(EventFilter filter, {String? cursor}) =>
      _run((me) async {
        final p = await _remote.fetchEvents(
          EventQueryModel.fromEntity(filter, cursor: cursor),
          me,
        );
        return EventPage(
          items: _storeAll(p.items),
          nextCursor: p.nextCursor,
          total: p.total,
          sportCounts: p.sportCounts,
          cities: p.cities,
        );
      });

  @override
  Future<Result<Event>> getEvent(String id) => _run((me) async {
    final e = _store(await _remote.fetchEvent(id, me));
    _changes.add(EventUpdated(e));
    return e;
  });

  @override
  Future<Result<List<Event>>> getClubEvents(
    String clubId, {
    bool attended = false,
  }) => _run(
    (me) async => _storeAll(
      await _remote.fetchClubEvents(clubId, me, attended: attended),
    ),
  );

  @override
  Future<Result<int>> countOwnUpcoming() =>
      _run((me) => _remote.countOwnUpcoming(me));

  @override
  Future<Result<CursorPage<PersonRef>>> getParticipants(
    String id, {
    String? cursor,
  }) => _run(
    (_) async =>
        (await _remote.fetchParticipants(id, cursor: cursor)).toEntity(),
  );

  @override
  Future<Result<void>> join(String id) => _optimistic(
    id,
    EventCapacity.joined,
    (me) => _remote.join(id, me),
    tickets: true,
  );

  @override
  Future<Result<void>> leave(String id) => _optimistic(
    id,
    EventCapacity.left,
    (me) => _remote.leave(id, me),
    tickets: true,
  );

  @override
  Future<Result<void>> setAttendance(String id, EventAttendance value) =>
      _optimistic(
        id,
        (e, _) => e.copyWith(my: e.my.copyWith(attendance: value)),
        (me) => _remote.setAttendance(id, value, me),
      );

  @override
  Future<Result<PaymentCheck>> pay(String id) => _save((me) async {
    final check = await _remote.pay(id, me);
    // Aprobado, pendiente o rechazado: el evento muestra cómo quedó.
    if (check != PaymentCheck.incomplete) {
      _publish(_store(await _remote.fetchEvent(id, me)));
    }
    if (check == PaymentCheck.approved) {
      _changes
        ..add(EventParticipantsChanged(id))
        ..add(const EventTicketsChanged());
    }
    return check;
  });

  Future<Result<Event>> _edited(
    Future<EventModel> Function(PersonRef me) send,
  ) => _save((me) async {
    final e = _store(await send(me));
    _publish(e);
    return e;
  });

  @override
  Future<Result<Event>> create(EventDraft draft) =>
      _edited((me) => _remote.create(EventRequestModel.fromEntity(draft), me));

  @override
  Future<Result<Event>> update(String id, EventDraft draft) => _edited(
    (me) => _remote.update(id, EventRequestModel.fromEntity(draft), me),
  );

  @override
  Future<Result<void>> cancel(String id, String reason) async {
    final r = await _edited((me) => _remote.cancel(id, reason, me));
    if (r is Ok<Event>) _changes.add(const EventTicketsChanged());
    return r;
  }

  @override
  Future<Result<void>> invite(String id, List<String> personIds) =>
      _save((_) => _remote.invite(id, personIds));

  @override
  Future<Result<void>> declineInvite(String id) =>
      _save((me) => _remote.declineInvite(id, me));

  @override
  Future<Result<EventPayments>> getPayments(String id) =>
      _run((_) async => (await _remote.fetchPayments(id)).toEntity());

  /// Tras inscribir o quitar a alguien, el evento cambió en el servidor.
  Future<void> _refresh(String id, PersonRef me) async {
    _publish(_store(await _remote.fetchEvent(id, me)));
    _changes.add(EventParticipantsChanged(id));
  }

  @override
  Future<Result<void>> registerAttendee(String id, AttendeeDraft draft) =>
      _save((me) async {
        await _remote.registerAttendee(
          id,
          AttendeeRequestModel.fromEntity(draft),
        );
        await _refresh(id, me);
      });

  @override
  Future<Result<void>> removeAttendee(String id, String personId) =>
      _save((me) async {
        await _remote.removeAttendee(id, personId);
        await _refresh(id, me);
      });

  @override
  Future<Result<ReminderStats>> getReminderStats(String id) =>
      _run((_) async => (await _remote.fetchReminderStats(id)).toEntity());

  // ── Sin señal ────────────────────────────────────────────────────────

  Future<EventsCacheModel> _readCache(String owner) async {
    try {
      return await _local.read(owner) ?? const EventsCacheModel();
    } catch (_) {
      return const EventsCacheModel();
    }
  }

  Future<void> _writeCache(String owner, EventsCacheModel cache) async {
    try {
      await _local.write(owner, cache);
    } catch (_) {
      // Sin almacenamiento se sigue sin copia.
    }
  }

  static bool _offline(Object e) =>
      e is EventsException && e.code == EventsException.offline;

  @override
  Future<Result<TicketBook>> getTickets() => _run((me) async {
    try {
      final all = await _remote.fetchTickets(me);
      final saved = await _readCache(me.id);
      await _writeCache(
        me.id,
        EventsCacheModel(tickets: all, doors: saved.doors),
      );
      return TicketBook(tickets: [for (final t in all) t.toEntity()]);
    } catch (e) {
      if (!_offline(e)) rethrow;
      final saved = await _readCache(me.id);
      if (saved.tickets.isEmpty) rethrow;
      return TicketBook(
        tickets: [for (final t in saved.tickets) t.toEntity()],
        offline: true,
      );
    }
  });

  /// Envía los ingresos validados sin señal (si sigue sin señal, quedan).
  Future<void> _flushCheckIns(String id, PersonRef me) async {
    final codes = _pendingCheckIns[id];
    while (codes != null && codes.isNotEmpty) {
      await _remote.checkIn(id, codes.first, me);
      codes.removeAt(0);
    }
    _pendingCheckIns.remove(id);
  }

  @override
  Future<Result<DoorList>> getDoor(String id) => _run((me) async {
    try {
      await _flushCheckIns(id, me);
      final door = await _remote.fetchDoor(id);
      final saved = await _readCache(me.id);
      await _writeCache(
        me.id,
        EventsCacheModel(
          tickets: saved.tickets,
          doors: {...saved.doors, id: door},
        ),
      );
      return door.toEntity();
    } catch (e) {
      if (!_offline(e)) rethrow;
      final saved = (await _readCache(me.id)).doors[id];
      if (saved == null) rethrow;
      return saved.toEntity(offline: true);
    }
  });

  @override
  Future<Result<CheckInResult>> checkIn(String id, String code) =>
      _save((me) async {
        try {
          return (await _remote.checkIn(id, code, me)).toEntity();
        } catch (e) {
          if (!_offline(e)) rethrow;
          return _checkInSaved(id, code, me);
        }
      });

  /// Valida con la lista guardada y deja el ingreso para enviarlo.
  Future<CheckInResult> _checkInSaved(
    String id,
    String code,
    PersonRef me,
  ) async {
    final saved = await _readCache(me.id);
    final door = saved.doors[id];
    if (door == null) throw const EventsException(EventsException.offline);
    final key = code.startsWith('QR-') ? code.substring(3) : code;
    final all = [for (final a in door.attendees) a.toEntity()];
    final i = all.indexWhere((a) => a.ticketId == key);
    if (i < 0) return const CheckInResult(outcome: CheckInOutcome.notFound);
    final a = all[i];
    switch (a.status) {
      case TicketStatus.used:
        return CheckInResult(outcome: CheckInOutcome.alreadyUsed, attendee: a);
      case TicketStatus.voided:
        return CheckInResult(outcome: CheckInOutcome.invalid, attendee: a);
      case TicketStatus.valid:
        final done = a.checkedIn(_now(), me.name);
        all[i] = done;
        (_pendingCheckIns[id] ??= []).add(code);
        await _writeCache(
          me.id,
          EventsCacheModel(
            tickets: saved.tickets,
            doors: {
              ...saved.doors,
              id: DoorListModel(
                eventId: id,
                attendees: [
                  for (final x in all) DoorAttendeeModel.fromEntity(x),
                ],
              ),
            },
          ),
        );
        return CheckInResult(outcome: CheckInOutcome.valid, attendee: done);
    }
  }

  @override
  Future<Result<void>> markRecorded(String id) => _optimistic(
    id,
    (e, _) => e.copyWith(my: e.my.copyWith(activityRecorded: true)),
    (me) => _remote.markRecorded(id, me),
  );
}
