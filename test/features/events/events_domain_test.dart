import 'package:app_elsa_360/core/domain/person_ref.dart';
import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/events/domain/entities/event.dart';
import 'package:app_elsa_360/features/events/domain/entities/event_change.dart';
import 'package:app_elsa_360/features/events/domain/entities/event_door.dart';
import 'package:app_elsa_360/features/events/domain/entities/event_failure.dart';
import 'package:app_elsa_360/features/events/domain/entities/event_query.dart';
import 'package:app_elsa_360/features/events/domain/entities/event_ticket.dart';
import 'package:app_elsa_360/features/events/domain/entities/event_viewer.dart';
import 'package:app_elsa_360/features/events/domain/services/event_capacity.dart';
import 'package:app_elsa_360/features/events/domain/services/event_permissions.dart';
import 'package:app_elsa_360/features/events/domain/services/event_rules.dart';
import 'package:app_elsa_360/features/events/domain/usecases/save_event.dart';
import 'package:app_elsa_360/features/events/domain/validators/event_validators.dart';
import 'package:flutter_test/flutter_test.dart';

import 'events_test_helpers.dart';

const _me = PersonRef(id: 'u-laura', name: 'Laura Gómez');
const _org = PersonRef(id: 'org', name: 'Club Ciclístico Sabana');

/// Un evento en UTC que empieza a las [hour] del día de [testNow].
Event _event({
  int dayOffset = 1,
  int hour = 11,
  int? capacity,
  int registered = 0,
  int waitlist = 0,
  bool isPrivate = false,
  bool cancelled = false,
  EventRole role = EventRole.none,
  MyRegistration my = const MyRegistration(),
  DateTime? deadline,
  String? externalUrl,
  int utcOffsetMinutes = -300,
  bool participantsPrivate = false,
}) {
  final start = DateTime.utc(
    testNow.year,
    testNow.month,
    testNow.day + dayOffset,
    hour,
  );
  return Event(
    id: 'e',
    name: 'Rodada',
    sport: EventSport.cycling,
    startsAt: start,
    endsAt: EventRules.endFor(start),
    organizer: _org,
    capacity: capacity,
    registeredCount: registered,
    waitlistCount: waitlist,
    isPrivate: isPrivate,
    cancelled: cancelled,
    role: role,
    my: my,
    registrationDeadline: deadline,
    externalUrl: externalUrl,
    utcOffsetMinutes: utcOffsetMinutes,
    participantsPrivate: participantsPrivate,
  );
}

const _registered = MyRegistration(status: RegistrationStatus.registered);

void main() {
  group('EventRules', () {
    test('sin hora de fin dura 4 horas', () {
      final start = DateTime.utc(2026, 12, 13, 11);
      expect(EventRules.endFor(start), DateTime.utc(2026, 12, 13, 15));
      final end = DateTime.utc(2026, 12, 13, 12);
      expect(EventRules.endFor(start, end), end);
    });

    test('cancelar la inscripción: hasta que empieza', () {
      final e = _event(my: _registered);
      expect(EventRules.canCancelRegistration(e, e.startsAt), isFalse);
      expect(
        EventRules.canCancelRegistration(
          e,
          e.startsAt.subtract(const Duration(minutes: 1)),
        ),
        isTrue,
      );
      expect(
        EventRules.canCancelRegistration(_event(), e.startsAt),
        isFalse,
        reason: 'sin inscripción no hay nada que cancelar',
      );
    });

    test('la inscripción cierra en la fecha límite o al empezar', () {
      final e = _event();
      final before = e.startsAt.subtract(const Duration(minutes: 1));
      expect(EventRules.registrationOpen(e, before), isTrue);
      expect(EventRules.registrationOpen(e, e.startsAt), isFalse);
      final limited = _event(
        deadline: e.startsAt.subtract(const Duration(days: 1)),
      );
      expect(EventRules.registrationOpen(limited, before), isFalse);
      expect(
        EventRules.registrationOpen(_event(cancelled: true), before),
        isFalse,
      );
    });

    test('la puerta abre 2 horas antes y cierra al terminar', () {
      final e = _event();
      final opens = e.startsAt.subtract(EventRules.checkInBefore);
      expect(
        EventRules.doorOpen(e, opens.subtract(const Duration(seconds: 1))),
        isFalse,
      );
      expect(EventRules.doorOpen(e, opens), isTrue);
      expect(EventRules.doorOpen(e, e.endsAt), isFalse);
    });

    test('registrar como actividad: al terminar, inscrita y una sola vez', () {
      final e = _event(my: _registered);
      expect(EventRules.canRecordActivity(e, e.startsAt), isFalse);
      expect(EventRules.canRecordActivity(e, e.endsAt), isTrue);
      expect(
        EventRules.canRecordActivity(
          e.copyWith(my: _registered.copyWith(activityRecorded: true)),
          e.endsAt,
        ),
        isFalse,
      );
      expect(EventRules.canRecordActivity(_event(), e.endsAt), isFalse);
    });

    test('repetir cada semana: como máximo 12 salidas', () {
      final first = DateTime.utc(2026, 12, 13, 11);
      final dates = EventRules.occurrences(
        first,
        const EventRecurrence(weeks: 3),
      );
      expect(dates, [
        first,
        first.add(const Duration(days: 7)),
        first.add(const Duration(days: 14)),
      ]);
      expect(
        EventRules.occurrences(first, const EventRecurrence(weeks: 40)),
        hasLength(EventRecurrence.maxWeeks),
      );
    });

    test('fases: hoy, en curso, finalizado y cancelado', () {
      final e = _event(dayOffset: 0, hour: 20);
      final morning = DateTime.utc(
        testNow.year,
        testNow.month,
        testNow.day,
        14,
      );
      expect(e.phase(morning), EventPhase.today);
      expect(e.phase(e.startsAt), EventPhase.live);
      expect(e.phase(e.endsAt), EventPhase.finished);
      expect(_event(cancelled: true).phase(morning), EventPhase.cancelled);
      expect(_event(dayOffset: 3).phase(morning), EventPhase.upcoming);
    });

    test('días que faltan y hora del lugar', () {
      final e = _event(dayOffset: 3, hour: 11);
      final now = DateTime.utc(testNow.year, testNow.month, testNow.day, 14);
      expect(e.daysUntil(now), 3);
      // 11:00 UTC son las 6:00 en Bogotá (UTC−5).
      expect(e.localStart.hour, 6);
      final mexico = _event(dayOffset: 3, utcOffsetMinutes: -360);
      expect(mexico.localStart.hour, 5);
    });
  });

  group('EventCapacity', () {
    test('cupos libres e ilimitados', () {
      expect(EventCapacity.spotsLeft(_event()), isNull);
      expect(EventCapacity.spotsLeft(_event(capacity: 50, registered: 48)), 2);
      expect(EventCapacity.spotsLeft(_event(capacity: 50, registered: 60)), 0);
    });

    test('con cupo entro; lleno, a la lista; privado, solicitud', () {
      final open = EventCapacity.joined(
        _event(capacity: 10, registered: 3),
        _me,
      );
      expect(open.my.status, RegistrationStatus.registered);
      expect(open.registeredCount, 4);
      expect(open.attendees.first, _me);

      final full = EventCapacity.joined(
        _event(capacity: 10, registered: 10, waitlist: 1),
        _me,
      );
      expect(full.my.status, RegistrationStatus.waitlisted);
      expect(full.my.waitlistPosition, 2);
      expect(full.registeredCount, 10);
      expect(full.waitlistCount, 2);

      final private = EventCapacity.joined(_event(isPrivate: true), _me);
      expect(private.my.status, RegistrationStatus.requested);
      expect(private.registeredCount, 0);
    });

    test('al salir, con lista de espera el cupo lo toma la primera', () {
      final e = _event(
        capacity: 10,
        registered: 10,
        waitlist: 2,
        my: _registered,
      );
      final left = EventCapacity.left(e, _me);
      expect(left.my.status, RegistrationStatus.none);
      expect(left.registeredCount, 10);
      expect(left.waitlistCount, 1);

      final alone = EventCapacity.left(
        _event(capacity: 10, registered: 5, my: _registered),
        _me,
      );
      expect(alone.registeredCount, 4);
    });

    test('la lista de espera es en orden de llegada', () {
      final (r, w) = EventCapacity.promote(['a', 'b'], ['c', 'd', 'e'], 4);
      expect(r, ['a', 'b', 'c', 'd']);
      expect(w, ['e']);
      final (all, none) = EventCapacity.promote(['a'], ['b', 'c'], null);
      expect(all, ['a', 'b', 'c']);
      expect(none, isEmpty);
    });
  });

  group('EventPermissions', () {
    final before = DateTime.utc(testNow.year, testNow.month, testNow.day, 9);

    test('el organizador edita hasta que empieza y cancela hasta el fin', () {
      final e = _event(role: EventRole.organizer);
      expect(EventPermissions.can(e, EventAction.edit, now: before), isTrue);
      expect(
        EventPermissions.can(e, EventAction.edit, now: e.startsAt),
        isFalse,
      );
      expect(
        EventPermissions.can(e, EventAction.cancel, now: e.startsAt),
        isTrue,
      );
      expect(
        EventPermissions.can(_event(), EventAction.edit, now: before),
        isFalse,
      );
    });

    test('validar entradas: staff u organizador con la puerta abierta', () {
      final e = _event(role: EventRole.staff);
      expect(
        EventPermissions.can(e, EventAction.checkIn, now: before),
        isFalse,
      );
      expect(
        EventPermissions.can(e, EventAction.checkIn, now: e.startsAt),
        isTrue,
      );
      expect(
        EventPermissions.can(_event(), EventAction.checkIn, now: e.startsAt),
        isFalse,
      );
      expect(
        EventPermissions.can(
          _event(),
          EventAction.checkIn,
          viewer: const EventViewer(elsaStaff: true),
          now: e.startsAt,
        ),
        isTrue,
      );
    });

    test('lista de inscritos privada: solo inscritos y organizador', () {
      final e = _event(participantsPrivate: true);
      expect(EventPermissions.can(e, EventAction.viewParticipants), isFalse);
      expect(
        EventPermissions.can(
          _event(participantsPrivate: true, my: _registered),
          EventAction.viewParticipants,
        ),
        isTrue,
      );
    });

    test('por qué no me puedo inscribir', () {
      expect(EventPermissions.joinBlock(_event(), before), isNull);
      expect(
        EventPermissions.joinBlock(_event(role: EventRole.organizer), before),
        JoinBlock.organizer,
      );
      expect(
        EventPermissions.joinBlock(_event(my: _registered), before),
        JoinBlock.alreadyIn,
      );
      expect(
        EventPermissions.joinBlock(_event(cancelled: true), before),
        JoinBlock.cancelled,
      );
      final e = _event();
      expect(EventPermissions.joinBlock(e, e.startsAt), JoinBlock.closed);
      expect(
        EventPermissions.joinBlock(
          _event(externalUrl: 'https://granfondo.com'),
          before,
        ),
        JoinBlock.external,
      );
    });

    test('precio, descuento, enlace y QR: solo staff de ELSA', () {
      expect(
        EventPermissions.canUseElsaFields(const EventViewer(elsaStaff: true)),
        isTrue,
      );
      expect(EventPermissions.canUseElsaFields(const EventViewer()), isFalse);
    });
  });

  group('EventValidators', () {
    test('fecha DD/MM/AAAA, hora HH:MM y en el futuro', () {
      expect(EventValidators.date(''), EventFieldError.empty);
      expect(EventValidators.date('31/02/2027'), EventFieldError.invalidDate);
      expect(EventValidators.date('13/12/2026'), isNull);
      expect(EventValidators.time('25:00'), EventFieldError.invalidTime);
      expect(EventValidators.time('06:30'), isNull);
      final now = DateTime.utc(2026, 12, 13, 12);
      // 6:30 en Bogotá son las 11:30 UTC: ya pasó.
      expect(
        EventValidators.moment('13/12/2026', '06:30', -300, now),
        EventFieldError.pastDate,
      );
      expect(EventValidators.moment('13/12/2026', '08:00', -300, now), isNull);
      expect(
        EventValidators.startUtc('13/12/2026', '06:00', -300),
        DateTime.utc(2026, 12, 13, 11),
      );
    });

    test('distancia, cupos, precio, descuento y enlace', () {
      expect(EventValidators.distance(''), isNull);
      expect(EventValidators.distance('73,9'), isNull);
      expect(EventValidators.distance('0'), EventFieldError.invalidNumber);
      expect(EventValidators.capacity(''), isNull);
      expect(EventValidators.capacity('1.500'), isNull);
      expect(EventValidators.capacity('0'), EventFieldError.invalidNumber);
      expect(EventValidators.price('85.000'), isNull);
      expect(EventValidators.price('-1'), EventFieldError.invalidNumber);
      expect(EventValidators.discount('100'), isNull);
      expect(EventValidators.discount('101'), EventFieldError.invalidNumber);
      expect(EventValidators.url('granfondo'), EventFieldError.invalidUrl);
      expect(EventValidators.url('https://granfondobogota.com'), isNull);
    });

    test('reglas, patrocinadores y logos', () {
      expect(
        EventValidators.rules(List.filled(EventRules.maxRules + 1, 'x')),
        EventFieldError.tooMany,
      );
      expect(
        EventValidators.sponsors(
          List.filled(
            EventRules.maxSponsors + 1,
            const EventSponsor(id: 's', name: 'Café Andino'),
          ),
        ),
        EventFieldError.tooMany,
      );
      expect(
        EventValidators.image('logo.gif', 10),
        EventFieldError.imageFormat,
      );
      expect(
        EventValidators.image('logo.png', EventValidators.maxImageBytes + 1),
        EventFieldError.imageSize,
      );
      expect(EventValidators.image('logo.webp', 1000), isNull);
      expect(EventValidators.isEmail('laura@correo.com'), isTrue);
      expect(EventValidators.isEmail('laura'), isFalse);
    });
  });

  group('casos de uso', () {
    late EventsWorld w;
    setUp(() => w = EventsWorld());

    test('oficial sin datos completos: pide confirmarlos', () async {
      final official = await w.event(EventsFake.homeId);
      expect(official.isOfficial, isTrue);
      expect(
        await w.join(official),
        isA<Err<void>>().having(
          (r) => r.failure,
          'failure',
          const EventFailure(EventFailureType.missingData),
        ),
      );
    });

    test('inscribirme a uno abierto publica el cambio', () async {
      final e = await w.event(EventsFake.openId);
      expect(await w.join(e), isA<Ok<void>>());
      await EventsWorld.flush();
      expect(
        w.changes.whereType<EventUpdated>().last.event.my.status,
        RegistrationStatus.registered,
      );
    });

    test('con Free solo 1 evento propio por venir', () async {
      final draft = EventDraft(
        name: 'Subida a La Calera',
        sport: EventSport.cycling,
        level: EventLevel.intermediate,
        startsAt: testNow.toUtc().add(const Duration(days: 5)),
        place: const EventPlace(name: 'Parque Simón Bolívar', city: 'Bogotá'),
      );
      const viewer = EventViewer();
      final first = await w.save(SaveEventParams(draft, viewer: viewer));
      expect(first, isA<Ok<Event>>());
      final second = await w.save(SaveEventParams(draft, viewer: viewer));
      expect(
        second,
        isA<Err<Event>>().having(
          (r) => r.failure,
          'failure',
          const EventFailure(EventFailureType.planLimit),
        ),
      );
    });

    test('precio sin ser staff: prohibido', () async {
      final draft = EventDraft(
        name: 'Clásica',
        sport: EventSport.cycling,
        level: EventLevel.intermediate,
        startsAt: testNow.toUtc().add(const Duration(days: 5)),
        place: const EventPlace(name: 'Parque', city: 'Bogotá'),
        price: 85000,
      );
      expect(await w.save(SaveEventParams(draft)), isA<Err<Event>>());
    });

    test('registrar como actividad suma a retos una sola vez', () async {
      final e = await w.event(EventsFake.pastId);
      expect(e.my.activityRecorded, isFalse);
      expect(await w.record(e), isA<Ok<void>>());
      final again = await w.event(EventsFake.pastId);
      expect(again.my.activityRecorded, isTrue);
      expect(await w.record(again), isA<Ok<void>>());
    });
  });

  group('EventsRepositoryImpl', () {
    late EventsWorld w;
    setUp(() => w = EventsWorld());

    test('inscribirme falla: se revierte y lo dice', () async {
      final e = await w.event(EventsFake.joinFailsId);
      final r = await w.repository.join(e.id);
      expect(r, isA<Err<void>>());
      await EventsWorld.flush();
      final updates = w.changes.whereType<EventUpdated>().toList();
      expect(updates.any((u) => u.event.my.isIn), isTrue);
      expect(updates.last.event.my.isIn, isFalse);
    });

    test('lleno: quedo en la lista de espera', () async {
      await w.event(EventsFake.fullId);
      expect(await w.repository.join(EventsFake.fullId), isA<Ok<void>>());
      final e = await w.event(EventsFake.fullId);
      expect(e.my.status, RegistrationStatus.waitlisted);
    });

    test('paginación por cursor sin repetir', () async {
      final first = (await w.repository.getEvents(const EventFilter())).ok;
      expect(first.items, hasLength(w.remote.pageSize));
      expect(first.nextCursor, isNotNull);
      final ids = {for (final e in first.items) e.id};
      var cursor = first.nextCursor;
      while (cursor != null) {
        final next = (await w.repository.getEvents(
          const EventFilter(),
          cursor: cursor,
        )).ok;
        for (final e in next.items) {
          expect(ids.add(e.id), isTrue, reason: '${e.id} se repite');
        }
        cursor = next.nextCursor;
      }
      expect(ids, hasLength(first.total));
    });

    test('sin señal: las entradas guardadas siguen disponibles', () async {
      final online = (await w.repository.getTickets()).ok;
      expect(online.offline, isFalse);
      expect(online.tickets, isNotEmpty);
      w.remote.offline = true;
      final saved = (await w.newRepository().getTickets()).ok;
      expect(saved.offline, isTrue);
      expect(saved.tickets.map((t) => t.id), online.tickets.map((t) => t.id));
    });

    test(
      'puerta sin señal: valida con la lista guardada y envía después',
      () async {
        final door = (await w.repository.getDoor(EventsFake.liveId)).ok;
        final before = door.checkedIn;
        final valid = door.attendees.firstWhere(
          (a) => a.status == TicketStatus.valid,
        );
        w.remote.offline = true;
        final r = (await w.repository.checkIn(
          EventsFake.liveId,
          valid.ticketId,
        )).ok;
        expect(r.outcome, CheckInOutcome.valid);
        final used = (await w.repository.checkIn(
          EventsFake.liveId,
          'usado',
        )).ok;
        expect(used.outcome, CheckInOutcome.alreadyUsed);
        final saved = (await w.repository.getDoor(EventsFake.liveId)).ok;
        expect(saved.offline, isTrue);
        expect(saved.checkedIn, before + 1);
        w.remote.offline = false;
        final synced = (await w.repository.getDoor(EventsFake.liveId)).ok;
        expect(synced.offline, isFalse);
        expect(synced.checkedIn, before + 1);
      },
    );

    test('al cambiar de cuenta no se mezclan los eventos', () async {
      await w.repository.join(EventsFake.openId);
      w.viewer = const PersonRef(id: 'u-otra', name: 'Otra');
      final e = await w.event(EventsFake.openId);
      expect(e.my.isIn, isFalse);
    });
  });
}
