import '../../../../core/domain/person_ref.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_door.dart';
import '../../domain/entities/event_payment.dart';
import '../../domain/entities/event_query.dart';
import '../../domain/entities/event_ticket.dart';
import '../../domain/services/event_capacity.dart';
import '../../domain/services/event_rules.dart';
import '../models/event_models.dart';
import 'events_exception.dart';
import 'events_remote_data_source.dart';

/// Servidor de eventos simulado. Sirve igual para todas las cuentas de
/// prueba; la persona es la que llega en cada llamada. Las fechas son
/// relativas a hoy, en hora de Bogotá (salvo la de México).
///
/// **Descubrir** (más de una página de 10)
/// - «Rodada ELSA x Ālma» ([registeredId]): **inscrita**, con QR, sorteo
///   activo («Eres 1 de 37») y «¿Confirmas tu asistencia?».
/// - «Subida a La Calera» ([openId]): gratis, cupos ilimitados: inscribirse
///   funciona.
/// - «Fondo nocturno a Zipaquirá» ([fullId]): **cupo lleno** (50 / 50):
///   al inscribirse entra a la **lista de espera**.
/// - «Gran Fondo Bogotá» ([externalId]): OFICIAL, **inscripción externa** y
///   punto por confirmar.
/// - «Trail Andes privado» ([privateId]): **privado**, «Solicitar
///   inscripción».
/// - «Clásica ELSA» ([paidId]): OFICIAL, **de pago** ($ 85.000, 50 % Pro):
///   el pago se aprueba. Pide los datos del perfil (EVT-011).
/// - «Gran Fondo Pro» ([proFreeId]): **gratis por ser Pro**.
/// - «Rodada de pago rechazado» ([declinedId]): el pago **no se aprueba**.
/// - «Vuelta al Embalse» ([cancelledId]): **cancelado** por lluvia.
/// - «Rodada en curso» ([liveId]): **empezó hace una hora**: soy staff y
///   valido entradas (23 de 37). Con el código `QR-usado` sale «YA USADO»;
///   con `QR-cancelado`, «NO VÁLIDO»; con cualquier otro, «NO ENCONTRADA».
/// - «Rodada del club hoy» ([organizerId]): **hoy, en 90 minutos**: la
///   **organizo** (club Sabana). Pagos, recordatorios, inscribir asistente y
///   la puerta abierta.
/// - «Rodadores del Norte» ([joinFailsId]): inscribirse **siempre falla** y
///   se revierte.
/// - «Fondo de la 80» ([waitlistedId]): estoy en la **lista de espera**
///   (puesto 2).
/// - «Gran Fondo Ciudad de México» ([otherZoneId]): **otra zona horaria**.
/// - Running en Medellín y una salida en Miami (filtro Ubicación).
/// - «Gran Fondo Medellín» ([homeId]): el «Próximo evento con tu
///   comunidad» de Inicio, en 12 días.
/// - Los eventos de los clubes (Elsa Club, UCI y Sabana), con los mismos
///   ids de antes: `e-patios`, `e-sabana`, `e-uci-1`, `e-uci-2`, `e-club`.
///
/// **Pasados**: «Vuelta a la Sabana» ([pastId], fui: **se puede registrar
/// como actividad** y tiene fotos), «Clínica de mecánica básica» y dos más
/// de Elsa Club a los que fui (beneficio del club, CLUB-034).
///
/// **Mis QRs**: la entrada de [registeredId], una usada y una de un evento
/// cancelado. **Staff de ELSA**: sí (se ven precio, QR y enlace externo).
/// **Límite Free**: no tengo eventos propios: el primero se crea; el
/// segundo pide Premium.
///
/// **Para pruebas**: [failLoads], [failMore], [failSaves], [offline] y
/// [payProcessing] (la pasarela deja el pago en proceso: no inscribe y el
/// evento muestra «Tu pago está en proceso»).
/// [emptyWorld]: sin eventos.
class FakeEventsRemoteDataSource implements EventsRemoteDataSource {
  FakeEventsRemoteDataSource({
    this.latency = const Duration(milliseconds: 600),
    this.pageSize = 10,
    this.participantsPageSize = 20,
    this.failLoads = false,
    this.failMore = false,
    this.failSaves = false,
    this.offline = false,
    this.elsaStaff = true,
    bool emptyWorld = false,
    Set<String> Function()? adminClubs,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       _adminClubs = adminClubs ?? (() => const {sabanaClubId, caleraClubId}) {
    if (!emptyWorld) _seed();
  }

  final Duration latency;
  final int pageSize;
  final int participantsPageSize;
  bool failLoads;
  bool failMore;
  bool failSaves;
  bool payProcessing = false;
  bool offline;
  bool elsaStaff;
  final DateTime Function() _now;

  /// Clubes que administra la persona (el backend ya lo sabe).
  final Set<String> Function() _adminClubs;

  static const elsaClubId = 'c-elsa';
  static const sabanaClubId = 'c-sabana';
  static const caleraClubId = 'c-calera';
  static const uciClubId = 'c-uci';

  static const registeredId = 'ev-alma';
  static const openId = 'ev-calera';
  static const fullId = 'ev-nocturna';
  static const externalId = 'ev-granfondo';
  static const homeId = 'e-gran-fondo-medellin';
  static const privateId = 'ev-privado';
  static const paidId = 'ev-clasica';
  static const proFreeId = 'ev-pro';
  static const declinedId = 'ev-rechazado';
  static const cancelledId = 'ev-cancelado';
  static const liveId = 'ev-en-curso';
  static const organizerId = 'ev-hoy';
  static const joinFailsId = 'ev-falla';
  static const waitlistedId = 'ev-espera';
  static const otherZoneId = 'ev-mexico';
  static const pastId = 'ev-pasado';

  /// Sin mi inscripción: se añade al leer.
  final Map<String, EventModel> _events = {};
  final Map<String, MyRegistrationModel> _mine = {};

  /// Eventos que creé (organizo).
  final Set<String> _created = {};
  final Map<String, List<DoorAttendeeModel>> _doors = {};
  final Map<String, List<EventPaymentRowModel>> _payments = {};
  final List<EventTicketModel> _history = [];
  int _ids = 0;

  /// Peticiones de la lista (pruebas: no hay cargas repetidas).
  int pageRequests = 0;

  /// Invitaciones enviadas (pruebas).
  final Map<String, List<String>> invited = {};

  static const _sabana = EventClubModel(
    id: sabanaClubId,
    name: 'Club Ciclístico Sabana',
  );
  static const _elsaClub = EventClubModel(id: elsaClubId, name: 'Elsa Club');
  static const _uci = EventClubModel(
    id: uciClubId,
    name: 'UCI Gran Fondo World Series Colombia',
  );
  static const _elsa = EventPersonModel(id: 'elsa', name: 'ELSA 360');
  static const _andres = EventPersonModel(id: 'a-andres', name: 'Andrés Rojas');

  static const _names = [
    'Laura Gómez', 'Andrés Rojas', 'Camila Torres', 'Juan Pérez', //
    'Daniela Cárdenas', 'Mateo Vargas', 'Felipe Ortiz', 'Lucía Herrera',
    'Diego Peña', 'Valeria Cano', 'Sofía Duarte', 'Carlos Ríos',
  ];

  static EventPersonModel _person(int i) => EventPersonModel(
    id: 'p-$i',
    name: i < _names.length
        ? _names[i]
        : '${_names[i % _names.length].split(' ').first} ${i + 1}',
  );

  static List<EventPersonModel> _people(int n) => [
    for (var i = 0; i < n.clamp(0, 3); i++) _person(i),
  ];

  /// Hora de Bogotá → UTC.
  DateTime _bogota(int days, int hour, [int minute = 0]) {
    final b = _now().toUtc().subtract(const Duration(hours: 5));
    return DateTime.utc(b.year, b.month, b.day + days, hour + 5, minute);
  }

  void _add(EventModel e, {MyRegistrationModel? mine}) {
    _events[e.id] = e;
    if (mine != null) _mine[e.id] = mine;
  }

  EventModel _event(
    String id,
    String name,
    DateTime start, {
    EventSport sport = EventSport.cycling,
    EventLevel level = EventLevel.intermediate,
    EventKind kind = EventKind.ride,
    EventPersonModel organizer = _andres,
    EventClubModel? club,
    String place = 'Parque Simón Bolívar',
    String address = 'Calle 63 #68-95',
    String city = 'Bogotá',
    double? km,
    int? capacity,
    int registered = 8,
    int waitlist = 0,
    String? externalUrl,
    int price = 0,
    int proDiscount = 0,
    bool qr = false,
    bool private = false,
    bool cancelled = false,
    String reason = '',
    int offset = -300,
    String zone = 'America/Bogota',
    EventRaffleModel? raffle,
    String? photos,
    List<String> rules = const [],
    List<EventClubModel> allies = const [],
    DateTime? deadline,
  }) => EventModel(
    id: id,
    name: name,
    sport: sport,
    level: level,
    kind: kind,
    startsAt: start,
    endsAt: EventRules.endFor(start),
    timeZone: zone,
    utcOffsetMinutes: offset,
    registrationDeadline: deadline,
    place: EventPlaceModel(name: place, address: address, city: city),
    description:
        'Salida en grupo a ritmo controlado. Lleva casco, luces y dos '
        'caramañolas.',
    distanceKm: km,
    capacity: capacity,
    registeredCount: registered,
    waitlistCount: waitlist,
    attendees: _people(registered),
    rules: rules,
    alliedClubs: allies,
    club: club,
    organizer: organizer,
    isPrivate: private,
    externalUrl: externalUrl,
    price: price,
    proDiscount: proDiscount,
    qrEntry: qr,
    cancelled: cancelled,
    cancelledReason: reason,
    photosUrl: photos,
    raffle: raffle,
  );

  void _seed() {
    const rules = [
      'Casco obligatorio.',
      'Respeta las señales de tránsito.',
      'Nadie se queda atrás.',
    ];
    const registered = MyRegistrationModel(
      status: RegistrationStatus.registered,
      attendance: EventAttendance.going,
    );
    _add(
      _event(
        registeredId,
        'Rodada ELSA x Ālma',
        _bogota(3, 6),
        organizer: const EventPersonModel(
          id: 'org-sabana',
          name: 'Club Ciclístico Sabana',
        ),
        club: _sabana,
        place: 'MIXA, El Poblado',
        address: 'Cra. 43E #5-106',
        city: 'Medellín',
        km: 73.9,
        capacity: 100,
        registered: 37,
        qr: true,
        rules: rules,
        allies: const [EventClubModel(id: 'c-alma', name: 'Ālma')],
        deadline: _bogota(1, 23, 59),
        raffle: EventRaffleModel(
          prize: r'Bono de $ 100.000',
          closesAt: _bogota(2, 20),
          participants: 37,
        ),
      ),
      mine: registered.copyWith(
        attendance: EventAttendance.unconfirmed,
        ticketId: () => 't-$registeredId',
      ),
    );
    _add(
      _event(
        openId,
        'Subida a La Calera',
        _bogota(5, 6),
        place: 'Parque de Usaquén',
        km: 42,
        rules: rules,
        registered: 12,
      ),
    );
    _add(
      _event(
        fullId,
        'Fondo nocturno a Zipaquirá',
        _bogota(4, 18),
        level: EventLevel.advanced,
        km: 90,
        capacity: 50,
        registered: 50,
        waitlist: 3,
        place: '',
      ),
    );
    _add(
      _event(
        externalId,
        'Gran Fondo Bogotá',
        _bogota(25, 6),
        kind: EventKind.official,
        organizer: _elsa,
        level: EventLevel.advanced,
        km: 120,
        registered: 412,
        place: '',
        externalUrl: 'https://granfondobogota.com',
      ),
    );
    _add(
      _event(
        privateId,
        'Trail Andes privado',
        _bogota(9, 7),
        sport: EventSport.running,
        km: 21,
        capacity: 30,
        registered: 11,
        private: true,
        place: 'Vereda La Aguadita',
        city: 'Fusagasugá',
      ),
    );
    _add(
      _event(
        paidId,
        'Clásica ELSA',
        _bogota(12, 6),
        kind: EventKind.official,
        organizer: _elsa,
        km: 85,
        capacity: 200,
        registered: 64,
        price: 85000,
        proDiscount: 50,
        qr: true,
        rules: rules,
      ),
    );
    _add(
      _event(
        proFreeId,
        'Gran Fondo Pro',
        _bogota(14, 6),
        kind: EventKind.official,
        organizer: _elsa,
        km: 100,
        registered: 21,
        price: 60000,
        proDiscount: 100,
        qr: true,
      ),
    );
    _add(
      _event(
        declinedId,
        'Rodada de pago rechazado',
        _bogota(16, 6),
        kind: EventKind.official,
        organizer: _elsa,
        km: 60,
        registered: 5,
        price: 40000,
      ),
    );
    _add(
      _event(
        cancelledId,
        'Vuelta al Embalse',
        _bogota(6, 6),
        km: 70,
        registered: 18,
        cancelled: true,
        reason: 'Por lluvia fuerte en la vía',
        place: 'Embalse del Neusa',
      ),
    );
    final liveStart = _now().toUtc().subtract(const Duration(hours: 1));
    _add(
      _event(
        liveId,
        'Rodada en curso',
        DateTime.utc(
          liveStart.year,
          liveStart.month,
          liveStart.day,
          liveStart.hour,
        ),
        km: 55,
        capacity: 40,
        registered: 37,
        qr: true,
      ).copyWith(role: EventRole.staff),
    );
    final soon = _now().toUtc().add(const Duration(minutes: 90));
    _add(
      _event(
        organizerId,
        'Rodada del club hoy',
        DateTime.utc(soon.year, soon.month, soon.day, soon.hour, soon.minute),
        organizer: const EventPersonModel(
          id: 'org-sabana',
          name: 'Club Ciclístico Sabana',
        ),
        club: _sabana,
        km: 48,
        capacity: 60,
        registered: 14,
        price: 85000,
        proDiscount: 15,
        qr: true,
        rules: rules,
      ),
    );
    _add(
      _event(
        joinFailsId,
        'Rodadores del Norte',
        _bogota(7, 6),
        km: 50,
        registered: 9,
      ),
    );
    _add(
      _event(
        waitlistedId,
        'Fondo de la 80',
        _bogota(8, 6),
        km: 80,
        capacity: 25,
        registered: 25,
        waitlist: 4,
      ),
      mine: const MyRegistrationModel(
        status: RegistrationStatus.waitlisted,
        waitlistPosition: 2,
      ),
    );
    _add(
      _event(
        otherZoneId,
        'Gran Fondo Ciudad de México',
        _bogota(30, 7),
        km: 110,
        registered: 240,
        offset: -360,
        zone: 'America/Mexico_City',
        place: 'Bosque de Chapultepec',
        city: 'Ciudad de México',
      ),
    );
    _add(
      _event(
        homeId,
        'Gran Fondo Medellín',
        _bogota(12, 6),
        kind: EventKind.official,
        level: EventLevel.advanced,
        km: 138.1,
        capacity: 1500,
        registered: 846,
        place: 'Parque de las Luces',
        city: 'Medellín',
        rules: rules,
      ),
    );
    _add(
      _event(
        'ev-10k',
        '10K Medellín',
        _bogota(10, 7),
        sport: EventSport.running,
        level: EventLevel.beginner,
        km: 10,
        capacity: 500,
        registered: 320,
        place: 'Parque de los Pies Descalzos',
        city: 'Medellín',
      ),
    );
    _add(
      _event(
        'ev-miami',
        'Key Biscayne Ride',
        _bogota(18, 7),
        km: 65,
        registered: 4,
        capacity: 50,
        place: 'Rickenbacker Causeway',
        city: 'Miami',
      ),
    );
    _add(
      _event(
        'ev-natacion',
        'Travesía en aguas abiertas',
        _bogota(20, 8),
        sport: EventSport.swimming,
        km: 3,
        registered: 15,
        place: 'Laguna de Guatavita',
        city: 'Guatavita',
      ),
    );
    _add(
      _event(
        'ev-mtb',
        'MTB Chicaque',
        _bogota(11, 7),
        sport: EventSport.mtb,
        level: EventLevel.advanced,
        km: 35,
        registered: 22,
        place: 'Parque Natural Chicaque',
        city: 'San Antonio del Tequendama',
      ),
    );

    // Eventos de los clubes (CLUB-024).
    final sunday = DateTime.sunday - _now().weekday;
    final nextSunday = sunday <= 0 ? sunday + 7 : sunday;
    const ride = 'Rodada de los domingos al Alto de Patios';
    const night = 'Fondo nocturno por la Sabana';
    const clinic = 'Clínica de mecánica básica';
    _add(
      _event(
        'e-patios',
        ride,
        _bogota(nextSunday, 6),
        club: _elsaClub,
        organizer: _andres,
      ),
    );
    _add(
      _event(
        'e-sabana',
        night,
        _bogota(nextSunday + 6, 18),
        club: _elsaClub,
        place: 'Embalse del Neusa',
      ),
    );
    _add(_event('e-uci-1', clinic, _bogota(nextSunday, 9), club: _uci));
    _add(
      _event(
        'e-uci-2',
        ride,
        _bogota(nextSunday + 6, 6),
        club: _uci,
        place: 'Embalse del Neusa',
      ),
    );
    _add(_event('e-club', night, _bogota(nextSunday + 2, 18), club: _sabana));

    // Pasados.
    const went = MyRegistrationModel(
      status: RegistrationStatus.registered,
      attendance: EventAttendance.going,
    );
    _add(
      _event(
        pastId,
        'Vuelta a la Sabana',
        _bogota(-6, 6),
        km: 82.4,
        registered: 44,
        photos: 'https://elsa360.com/fotos/vuelta-sabana',
        raffle: EventRaffleModel(
          prize: 'Casco de ruta',
          closesAt: _bogota(-7, 20),
          participants: 44,
          winners: const [
            RaffleWinnerModel(
              position: 1,
              person: EventPersonModel(id: 'p-0', name: 'Laura Gómez'),
              prize: 'Casco de ruta',
            ),
            RaffleWinnerModel(
              position: 2,
              person: EventPersonModel(id: 'p-1', name: 'Andrés Rojas'),
              prize: 'Casco de ruta',
            ),
          ],
          seed: '8f3a9c21e4',
        ),
      ),
      mine: went,
    );
    _add(
      _event('e-past-1', clinic, _bogota(-12, 9), club: _elsaClub),
      mine: went,
    );
    _add(
      _event('e-past-2', ride, _bogota(-20, 6), club: _elsaClub),
      mine: went,
    );
    _add(
      _event(
        'e-past-3',
        night,
        _bogota(-33, 18),
        club: _elsaClub,
        place: 'Embalse del Neusa',
      ),
      mine: went,
    );

    // Puertas.
    _doors[liveId] = [
      // 38 entradas, una anulada: «Ingresaron 23 de 37» (EVT-026).
      for (var i = 0; i < 38; i++)
        DoorAttendeeModel(
          ticketId: i == 0 ? 'usado' : (i == 1 ? 'cancelado' : 'd-$i'),
          name: _person(i).name,
          document: 'CC ${1020345678 + i * 7}',
          email: 'persona$i@correo.com',
          method: i.isEven ? TicketMethod.online : TicketMethod.free,
          status: i == 1
              ? TicketStatus.voided
              : (i < 24 ? TicketStatus.used : TicketStatus.valid),
          usedAt: i != 1 && i < 24
              ? liveStart.add(Duration(minutes: 10 + i))
              : null,
          validatedBy: i != 1 && i < 24 ? 'Andrés Rojas' : null,
          door: i != 1 && i < 24 ? 'Entrada norte' : null,
        ),
    ];
    _doors[organizerId] = [
      for (var i = 0; i < 14; i++)
        DoorAttendeeModel(
          ticketId: 'h-$i',
          name: _person(i).name,
          document: 'CC ${1030111222 + i * 13}',
          email: 'socio$i@correo.com',
          method: i < 12 ? TicketMethod.online : TicketMethod.cash,
        ),
    ];
    _payments[organizerId] = [
      for (var i = 0; i < 12; i++)
        EventPaymentRowModel(
          id: 'pay-$i',
          name: _person(i).name,
          status: PaymentStatus.approved,
          method: TicketMethod.online,
          amount: 85000,
          proDiscount: i.isEven ? 12750 : 0,
        ),
      const EventPaymentRowModel(
        id: 'pay-cash',
        name: 'Diego Peña',
        status: PaymentStatus.pending,
        method: TicketMethod.cash,
        amount: 85000,
        registeredBy: 'Andrés Rojas',
      ),
      const EventPaymentRowModel(
        id: 'pay-pending',
        name: 'Valeria Cano',
        status: PaymentStatus.pending,
        method: TicketMethod.online,
        amount: 85000,
      ),
      const EventPaymentRowModel(
        id: 'pay-expired',
        name: 'Sofía Duarte',
        status: PaymentStatus.expired,
        method: TicketMethod.online,
        amount: 85000,
      ),
    ];
    _history
      ..add(
        EventTicketModel(
          id: 't-usada',
          eventId: pastId,
          eventName: 'Vuelta a la Sabana',
          startsAt: _bogota(-6, 6),
          code: 'QR-t-usada',
          status: TicketStatus.used,
          usedAt: _bogota(-6, 5, 42),
        ),
      )
      ..add(
        EventTicketModel(
          id: 't-cancelada',
          eventId: cancelledId,
          eventName: 'Vuelta al Embalse',
          startsAt: _bogota(6, 6),
          code: 'QR-t-cancelada',
          status: TicketStatus.voided,
          eventCancelled: true,
        ),
      );
  }

  Future<void> _wait({bool fail = false}) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (offline) throw const EventsException(EventsException.offline);
    if (fail) throw const EventsException(EventsException.failed);
  }

  Never _throw(String code) => throw EventsException(code);

  EventModel _raw(String id) => _events[id] ?? _throw(EventsException.notFound);

  /// El evento como lo ve la persona.
  EventModel _read(String id, PersonRef me) {
    final e = _raw(id);
    final organizer =
        _created.contains(id) ||
        (e.club != null && _adminClubs().contains(e.club!.id));
    return e.copyWith(
      role: organizer ? EventRole.organizer : e.role,
      my: _mine[id] ?? const MyRegistrationModel(),
      attendees: [
        if (_mine[id]?.status == RegistrationStatus.registered)
          EventPersonModel.fromEntity(me),
        ...e.attendees.where((p) => p.id != me.id),
      ].take(3).toList(),
    );
  }

  (List<T>, String?) _page<T>(List<T> all, String? cursor, int size) {
    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = start + size;
    return (
      all.skip(start).take(size).toList(),
      end < all.length ? '$end' : null,
    );
  }

  bool _inScope(EventModel e, EventQueryModel q, DateTime now) {
    final entity = e.toEntity();
    final past = entity.cancelled
        ? !now.isBefore(entity.startsAt)
        : !now.isBefore(entity.endsAt);
    return switch (q.scope) {
      EventScope.discover => !past,
      EventScope.mine =>
        !past &&
            (e.my.status != RegistrationStatus.none ||
                e.role == EventRole.organizer),
      EventScope.past =>
        past &&
            (e.my.status == RegistrationStatus.registered ||
                e.role == EventRole.organizer),
    };
  }

  bool _matches(EventModel e, EventQueryModel q) {
    final text = q.text.toLowerCase();
    final day = e.startsAt.toUtc().add(Duration(minutes: e.utcOffsetMinutes));
    final d = DateTime(day.year, day.month, day.day);
    return (text.isEmpty ||
            e.name.toLowerCase().contains(text) ||
            e.place.city.toLowerCase().contains(text)) &&
        (q.clubId == null || e.club?.id == q.clubId) &&
        (q.cities.isEmpty || q.cities.contains(e.place.city)) &&
        (q.from == null || !d.isBefore(q.from!)) &&
        (q.to == null || !d.isAfter(q.to!));
  }

  @override
  Future<EventViewerModel> fetchViewer() async {
    await _wait(fail: failLoads);
    return EventViewerModel(elsaStaff: elsaStaff);
  }

  @override
  Future<EventPageModel> fetchEvents(
    EventQueryModel query,
    PersonRef me,
  ) async {
    pageRequests++;
    await _wait(fail: failLoads || (failMore && query.cursor != null));
    final now = _now();
    final scoped = [
      for (final id in _events.keys)
        if (_read(id, me) case final e
            when _inScope(e, query, now) && _matches(e, query))
          e,
    ];
    final items = [
      for (final e in scoped)
        if (query.sports.isEmpty || query.sports.contains(e.sport)) e,
    ];
    items.sort(
      (a, b) => switch (query.sort) {
        EventSort.popular => b.registeredCount.compareTo(a.registeredCount),
        // Los pasados, del más reciente al más antiguo.
        EventSort.soonest when query.scope == EventScope.past =>
          b.startsAt.compareTo(a.startsAt),
        EventSort.soonest => a.startsAt.compareTo(b.startsAt),
      },
    );
    final (page, next) = _page(items, query.cursor, pageSize);
    return EventPageModel(
      items: page,
      nextCursor: next,
      total: items.length,
      sportCounts: {
        for (final s in EventSport.values)
          s: scoped.where((e) => e.sport == s).length,
      },
      cities: {
        for (final e in _events.values)
          if (e.place.city.isNotEmpty) e.place.city,
      }.toList()..sort(),
    );
  }

  @override
  Future<EventModel> fetchEvent(String id, PersonRef me) async {
    await _wait(fail: failLoads);
    return _read(id, me);
  }

  @override
  Future<List<EventModel>> fetchClubEvents(
    String clubId,
    PersonRef me, {
    bool attended = false,
  }) async {
    await _wait(fail: failLoads);
    final now = _now();
    final all = [
      for (final id in _events.keys)
        if (_read(id, me) case final e when e.club?.id == clubId)
          if (attended
              ? e.endsAt.isBefore(now) &&
                    !e.cancelled &&
                    e.my.status == RegistrationStatus.registered
              : e.endsAt.isAfter(now))
            e,
    ]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return all;
  }

  @override
  Future<int> countOwnUpcoming(PersonRef me) async {
    await _wait(fail: failLoads);
    final now = _now();
    return _created
        .where(
          (id) => _events[id]!.club == null && _events[id]!.endsAt.isAfter(now),
        )
        .length;
  }

  @override
  Future<ParticipantsPageModel> fetchParticipants(
    String id, {
    String? cursor,
  }) async {
    await _wait(fail: failLoads || (failMore && cursor != null));
    final e = _raw(id);
    final all = [for (var i = 0; i < e.registeredCount; i++) _person(i)];
    final (page, next) = _page(all, cursor, participantsPageSize);
    return ParticipantsPageModel(items: page, nextCursor: next);
  }

  @override
  Future<EventModel> join(String id, PersonRef me) async {
    await _wait(fail: failSaves || id == joinFailsId);
    final raw = _raw(id);
    final e = _read(id, me);
    final entity = e.toEntity();
    if (entity.cancelled || !_now().isBefore(entity.startsAt)) {
      _throw(EventsException.closed);
    }
    if (entity.isExternal) _throw(EventsException.forbidden);
    if (!entity.isFree && entity.proDiscount < 100) {
      _throw(EventsException.forbidden);
    }
    if (entity.my.isIn) return e;
    final status = EventCapacity.joinStatus(entity);
    switch (status) {
      case RegistrationStatus.registered:
        _events[id] = raw.copyWith(registeredCount: raw.registeredCount + 1);
        _mine[id] = MyRegistrationModel(
          status: status,
          attendance: EventAttendance.going,
          ticketId: raw.qrEntry ? 't-$id' : null,
        );
        _doors[id]?.add(DoorAttendeeModel(ticketId: 't-$id', name: me.name));
      case RegistrationStatus.waitlisted:
        _events[id] = raw.copyWith(waitlistCount: raw.waitlistCount + 1);
        _mine[id] = MyRegistrationModel(
          status: status,
          waitlistPosition: raw.waitlistCount + 1,
        );
      default:
        _mine[id] = MyRegistrationModel(status: status);
    }
    return _read(id, me);
  }

  @override
  Future<EventModel> leave(String id, PersonRef me) async {
    await _wait(fail: failSaves);
    final raw = _raw(id);
    final was = _mine.remove(id)?.status ?? RegistrationStatus.none;
    switch (was) {
      case RegistrationStatus.registered:
        // Si hay lista de espera, entra la primera: el cupo no queda libre.
        _events[id] = raw.waitlistCount > 0
            ? raw.copyWith(waitlistCount: raw.waitlistCount - 1)
            : raw.copyWith(registeredCount: raw.registeredCount - 1);
        _doors[id]?.removeWhere((a) => a.ticketId == 't-$id');
      case RegistrationStatus.waitlisted:
        _events[id] = raw.copyWith(waitlistCount: raw.waitlistCount - 1);
      default:
        break;
    }
    return _read(id, me);
  }

  @override
  Future<EventModel> setAttendance(
    String id,
    EventAttendance value,
    PersonRef me,
  ) async {
    await _wait(fail: failSaves);
    final my = _mine[id];
    if (my == null || my.status != RegistrationStatus.registered) {
      _throw(EventsException.forbidden);
    }
    _mine[id] = my.copyWith(attendance: value);
    return _read(id, me);
  }

  @override
  Future<PaymentCheck> pay(String id, PersonRef me) async {
    await _wait(fail: failSaves);
    final raw = _raw(id);
    final mine = _mine[id] ?? const MyRegistrationModel();
    if (id == declinedId) {
      _mine[id] = mine.copyWith(payment: EventPaymentState.failed);
      return PaymentCheck.declined;
    }
    if (payProcessing || (id != paidId && id != proFreeId)) {
      _mine[id] = mine.copyWith(payment: EventPaymentState.pending);
      return PaymentCheck.processing;
    }
    _events[id] = raw.copyWith(registeredCount: raw.registeredCount + 1);
    _mine[id] = MyRegistrationModel(
      status: RegistrationStatus.registered,
      attendance: EventAttendance.going,
      ticketId: raw.qrEntry ? 't-$id' : null,
    );
    return PaymentCheck.approved;
  }

  EventModel _fromRequest(
    String id,
    EventRequestModel r,
    PersonRef me, {
    DateTime? start,
    String? seriesId,
  }) {
    final starts = start ?? r.startsAt;
    final club = r.clubId == null
        ? null
        : EventClubModel(id: r.clubId!, name: _clubName(r.clubId!));
    return EventModel(
      id: id,
      name: r.name,
      sport: r.sport,
      level: r.level,
      startsAt: starts,
      endsAt: r.endsAt == null
          ? EventRules.endFor(starts)
          : starts.add(r.endsAt!.difference(r.startsAt)),
      place: r.place,
      description: r.description,
      distanceKm: r.distanceKm,
      capacity: r.capacity,
      rules: r.rules,
      club: club,
      organizer: EventPersonModel.fromEntity(me),
      isPrivate: r.isPrivate,
      participantsPrivate: r.participantsPrivate,
      externalUrl: r.externalUrl,
      price: r.price,
      proDiscount: r.proDiscount,
      qrEntry: r.qrEntry,
      sponsors: r.sponsors,
      seriesId: seriesId,
    );
  }

  static String _clubName(String id) => switch (id) {
    sabanaClubId => 'Club Ciclístico Sabana',
    caleraClubId => 'Grupeta La Calera',
    elsaClubId => 'Elsa Club',
    _ => 'Club',
  };

  @override
  Future<EventModel> create(EventRequestModel request, PersonRef me) async {
    await _wait(fail: failSaves);
    final first = 'ev-new-${++_ids}';
    final dates = EventRules.occurrences(
      request.startsAt,
      EventRecurrence(weeks: request.repeatWeeks),
    );
    final series = dates.length > 1 ? 's-$_ids' : null;
    for (final (i, d) in dates.indexed) {
      final id = i == 0 ? first : '$first-$i';
      _events[id] = _fromRequest(id, request, me, start: d, seriesId: series);
      _created.add(id);
    }
    return _read(first, me);
  }

  @override
  Future<EventModel> update(
    String id,
    EventRequestModel request,
    PersonRef me,
  ) async {
    await _wait(fail: failSaves);
    final e = _raw(id);
    final next = _fromRequest(id, request, me, seriesId: e.seriesId);
    _events[id] = next.copyWith(
      registeredCount: e.registeredCount,
      waitlistCount: e.waitlistCount,
      attendees: e.attendees,
    );
    return _read(id, me);
  }

  @override
  Future<EventModel> cancel(String id, String reason, PersonRef me) async {
    await _wait(fail: failSaves);
    _events[id] = _raw(id).copyWith(cancelled: true, cancelledReason: reason);
    return _read(id, me);
  }

  @override
  Future<void> invite(String id, List<String> personIds) async {
    await _wait(fail: failSaves);
    (invited[id] ??= []).addAll(personIds);
  }

  /// Invitaciones rechazadas: evento → personas.
  final Map<String, Set<String>> declined = {};

  @override
  Future<void> declineInvite(String id, PersonRef me) async {
    await _wait(fail: failSaves || id == joinFailsId);
    _raw(id);
    (declined[id] ??= {}).add(me.id);
  }

  @override
  Future<EventPaymentsModel> fetchPayments(String id) async {
    await _wait(fail: failLoads);
    _raw(id);
    return EventPaymentsModel(rows: [...?_payments[id]]);
  }

  @override
  Future<void> registerAttendee(String id, AttendeeRequestModel r) async {
    await _wait(fail: failSaves);
    final e = _raw(id);
    final name = r.name.isNotEmpty ? r.name : r.contact;
    _events[id] = e.copyWith(registeredCount: e.registeredCount + 1);
    (_payments[id] ??= []).add(
      EventPaymentRowModel(
        id: 'pay-${++_ids}',
        name: name,
        status: r.method == TicketMethod.courtesy
            ? PaymentStatus.approved
            : PaymentStatus.pending,
        method: r.method,
        amount: r.method == TicketMethod.courtesy ? 0 : e.price,
        registeredBy: 'Tú',
      ),
    );
    (_doors[id] ??= []).add(
      DoorAttendeeModel(
        ticketId: 'm-$_ids',
        name: name,
        email: r.contact.contains('@') ? r.contact : '',
        method: r.method,
      ),
    );
  }

  @override
  Future<void> removeAttendee(String id, String personId) async {
    await _wait(fail: failSaves);
    final e = _raw(id);
    _events[id] = e.waitlistCount > 0
        ? e.copyWith(waitlistCount: e.waitlistCount - 1)
        : e.copyWith(
            registeredCount: (e.registeredCount - 1).clamp(0, 1 << 30),
          );
  }

  @override
  Future<ReminderStatsModel> fetchReminderStats(String id) async {
    await _wait(fail: failLoads);
    _raw(id);
    return const ReminderStatsModel(sent: 1240, openedPercent: 61, failed: 2);
  }

  @override
  Future<List<EventTicketModel>> fetchTickets(PersonRef me) async {
    await _wait(fail: failLoads);
    return [
      for (final MapEntry(key: id, value: my) in _mine.entries)
        if (my.ticketId != null && _events[id] != null)
          EventTicketModel(
            id: my.ticketId!,
            eventId: id,
            eventName: _events[id]!.name,
            startsAt: _events[id]!.startsAt,
            utcOffsetMinutes: _events[id]!.utcOffsetMinutes,
            code: 'QR-${my.ticketId}',
            method: _events[id]!.price > 0
                ? TicketMethod.online
                : TicketMethod.free,
            status: _events[id]!.cancelled
                ? TicketStatus.voided
                : (my.checkedInAt != null
                      ? TicketStatus.used
                      : TicketStatus.valid),
            usedAt: my.checkedInAt,
            eventCancelled: _events[id]!.cancelled,
          ),
      ..._history,
    ];
  }

  @override
  Future<DoorListModel> fetchDoor(String id) async {
    await _wait(fail: failLoads);
    _raw(id);
    return DoorListModel(eventId: id, attendees: [...?_doors[id]]);
  }

  @override
  Future<CheckInResultModel> checkIn(
    String id,
    String code,
    PersonRef me,
  ) async {
    await _wait(fail: failSaves);
    final e = _raw(id);
    if (!e.qrEntry) {
      return const CheckInResultModel(outcome: CheckInOutcome.noQr);
    }
    final door = _doors[id] ?? [];
    final key = code.startsWith('QR-') ? code.substring(3) : code;
    final i = door.indexWhere((a) => a.ticketId == key);
    if (i < 0) {
      return const CheckInResultModel(outcome: CheckInOutcome.notFound);
    }
    final a = door[i];
    switch (a.status) {
      case TicketStatus.used:
        return CheckInResultModel(
          outcome: CheckInOutcome.alreadyUsed,
          attendee: a,
        );
      case TicketStatus.voided:
        return CheckInResultModel(outcome: CheckInOutcome.invalid, attendee: a);
      case TicketStatus.valid:
        final done = DoorAttendeeModel.fromEntity(
          a.toEntity().checkedIn(_now(), me.name),
        );
        door[i] = done;
        return CheckInResultModel(
          outcome: CheckInOutcome.valid,
          attendee: done,
        );
    }
  }

  @override
  Future<EventModel> markRecorded(String id, PersonRef me) async {
    await _wait(fail: failSaves);
    final my = _mine[id] ?? _throw(EventsException.forbidden);
    _mine[id] = my.copyWith(activityRecorded: true);
    return _read(id, me);
  }
}
