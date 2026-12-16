import '../../../../core/domain/person_ref.dart';
import '../../../clubs/domain/entities/club.dart';

/// Deportes del formulario «Crear evento» (EVT-005).
enum EventSport { cycling, running, swimming, mtb }

/// «Principiante · Intermedio · Avanzado» (EVT-005).
enum EventLevel { beginner, intermediate, advanced }

/// Quién lo organiza: una persona o un club (salida), o ELSA (OFICIAL).
enum EventKind { ride, official }

/// Mi inscripción. `requested`: evento privado, esperando al organizador;
/// `waitlisted`: lista de espera (propuesto, Penpot no la trae).
enum RegistrationStatus { none, requested, registered, waitlisted }

/// «¿Confirmas tu asistencia? Sí, voy | No puedo» (EVT-010).
enum EventAttendance { unconfirmed, going, notGoing }

/// Cómo va mi pago del evento. Solo `approved` inscribe: `pending` (la
/// pasarela aún no confirma) y `failed` (rechazado) se ven en el evento
/// sin contar como inscripción (propuesto).
enum EventPaymentState { none, pending, failed }

/// Qué puedo hacer yo con el evento además de inscribirme. Lo dice el
/// servidor: `organizer` (quien lo creó o administra su club) y `staff`
/// (staff de ELSA asignado a la puerta, EVT-026).
enum EventRole { none, organizer, staff }

/// Punto de salida. Sin [name] se ve «Punto por confirmar».
class EventPlace {
  const EventPlace({this.name = '', this.address = '', this.city = ''});

  final String name;

  /// «Cra. 43E #5-106».
  final String address;
  final String city;

  bool get confirmed => name.trim().isNotEmpty;
}

/// Patrocinador (EVT-005 · Patrocinio).
class EventSponsor {
  const EventSponsor({required this.id, required this.name, this.logoUrl});

  final String id;
  final String name;
  final String? logoUrl;
}

/// Por qué no participo en el sorteo (EVT-032).
enum RaffleBlock { womenOnly, notRegistered }

class RaffleWinner {
  const RaffleWinner({
    required this.position,
    required this.person,
    required this.prize,
  });

  final int position;
  final PersonRef person;
  final String prize;
}

/// Sorteo del evento (EVT-010 y 032). Lo hace el servidor con una semilla
/// publicada: la app solo lo muestra.
class EventRaffle {
  const EventRaffle({
    required this.prize,
    required this.closesAt,
    this.participants = 0,
    this.block,
    this.winners = const [],
    this.seed,
  });

  final String prize;
  final DateTime closesAt;
  final int participants;

  /// `null`: participo.
  final RaffleBlock? block;
  final List<RaffleWinner> winners;

  /// Semilla publicada al sortear.
  final String? seed;

  bool get done => winners.isNotEmpty;
  bool get joined => block == null;

  /// «3% de probabilidad».
  int get chancePercent =>
      participants == 0 || !joined ? 0 : (100 / participants).ceil();

  bool won(String personId) => winners.any((w) => w.person.id == personId);
}

/// Mi relación con el evento.
class MyRegistration {
  const MyRegistration({
    this.status = RegistrationStatus.none,
    this.waitlistPosition = 0,
    this.attendance = EventAttendance.unconfirmed,
    this.ticketId,
    this.checkedInAt,
    this.activityRecorded = false,
    this.payment = EventPaymentState.none,
  });

  final RegistrationStatus status;

  /// 1 = la siguiente en entrar.
  final int waitlistPosition;
  final EventAttendance attendance;

  /// Entrada con QR (si el evento la usa).
  final String? ticketId;
  final DateTime? checkedInAt;

  /// Ya lo registré como actividad.
  final bool activityRecorded;

  /// Pago en curso o rechazado (sin inscripción todavía).
  final EventPaymentState payment;

  bool get isRegistered => status == RegistrationStatus.registered;
  bool get isIn =>
      status == RegistrationStatus.registered ||
      status == RegistrationStatus.waitlisted ||
      status == RegistrationStatus.requested;

  MyRegistration copyWith({
    RegistrationStatus? status,
    int? waitlistPosition,
    EventAttendance? attendance,
    String? Function()? ticketId,
    DateTime? Function()? checkedInAt,
    bool? activityRecorded,
    EventPaymentState? payment,
  }) => MyRegistration(
    status: status ?? this.status,
    waitlistPosition: waitlistPosition ?? this.waitlistPosition,
    attendance: attendance ?? this.attendance,
    ticketId: ticketId != null ? ticketId() : this.ticketId,
    checkedInAt: checkedInAt != null ? checkedInAt() : this.checkedInAt,
    activityRecorded: activityRecorded ?? this.activityRecorded,
    payment: payment ?? this.payment,
  );
}

/// Un evento o salida: de una persona, de un club o de ELSA. Es la única
/// entidad de eventos de la app (los eventos del club también lo son, con
/// [club]).
///
/// Las horas van en UTC; [utcOffsetMinutes] y [timeZone] son los del lugar
/// del evento, para decir «hora del evento» cuando el teléfono está en otra
/// zona.
class Event {
  const Event({
    required this.id,
    required this.name,
    required this.sport,
    required this.startsAt,
    required this.endsAt,
    required this.organizer,
    this.level = EventLevel.intermediate,
    this.kind = EventKind.ride,
    this.timeZone = 'America/Bogota',
    this.utcOffsetMinutes = -300,
    this.registrationDeadline,
    this.place = const EventPlace(),
    this.description = '',
    this.distanceKm,
    this.capacity,
    this.registeredCount = 0,
    this.waitlistCount = 0,
    this.attendees = const [],
    this.rules = const [],
    this.alliedClubs = const [],
    this.club,
    this.isPrivate = false,
    this.participantsPrivate = false,
    this.externalUrl,
    this.price = 0,
    this.proDiscount = 0,
    this.qrEntry = false,
    this.cancelled = false,
    this.cancelledReason = '',
    this.routeImageUrl,
    this.photosUrl,
    this.raffle,
    this.sponsors = const [],
    this.seriesId,
    this.role = EventRole.none,
    this.my = const MyRegistration(),
  });

  final String id;
  final String name;
  final EventSport sport;
  final EventLevel level;
  final EventKind kind;

  /// En UTC.
  final DateTime startsAt;

  /// En UTC. Si el organizador no la da: inicio + 4 h.
  final DateTime endsAt;

  /// IANA, p. ej. `America/Bogota`.
  final String timeZone;
  final int utcOffsetMinutes;

  /// Hasta cuándo se inscribe (EVT-010 · «Fecha límite»). Sin ella, hasta
  /// que empieza.
  final DateTime? registrationDeadline;
  final EventPlace place;
  final String description;
  final double? distanceKm;

  /// `null`: «Cupos ilimitados».
  final int? capacity;
  final int registeredCount;
  final int waitlistCount;

  /// Los primeros inscritos, para los avatares.
  final List<PersonRef> attendees;
  final List<String> rules;
  final List<ClubRef> alliedClubs;

  /// El club que lo organiza.
  final ClubRef? club;
  final PersonRef organizer;

  /// Pide aprobación («Solicitar inscripción»).
  final bool isPrivate;

  /// «Inscritos solo para inscritos» (EVT-004).
  final bool participantsPrivate;

  /// La inscripción se hace fuera (EVT-010 · enlace externo).
  final String? externalUrl;

  /// En pesos colombianos. 0 = gratis.
  final int price;

  /// «Descuento Pro (%)»: 100 = gratis para Premium.
  final int proDiscount;

  /// Entrada con QR (EVT-004).
  final bool qrEntry;
  final bool cancelled;
  final String cancelledReason;
  final String? routeImageUrl;
  final String? photosUrl;
  final EventRaffle? raffle;
  final List<EventSponsor> sponsors;

  /// Salidas que se repiten comparten serie.
  final String? seriesId;
  final EventRole role;
  final MyRegistration my;

  bool get isOfficial => kind == EventKind.official;
  bool get isFree => price == 0;
  bool get isExternal => externalUrl != null && externalUrl!.isNotEmpty;
  bool get isOrganizer => role == EventRole.organizer;
  bool get unlimited => capacity == null;
  bool get isFull => capacity != null && registeredCount >= capacity!;

  /// Lo que paga quien es Premium.
  int get proPrice => (price * (100 - proDiscount) / 100).round();

  /// Precio para mí.
  int priceFor({required bool premium}) => premium ? proPrice : price;

  Event copyWith({
    String? name,
    DateTime? startsAt,
    DateTime? endsAt,
    int? registeredCount,
    int? waitlistCount,
    List<PersonRef>? attendees,
    bool? cancelled,
    String? cancelledReason,
    MyRegistration? my,
    EventRaffle? Function()? raffle,
  }) => Event(
    id: id,
    name: name ?? this.name,
    sport: sport,
    level: level,
    kind: kind,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt ?? this.endsAt,
    timeZone: timeZone,
    utcOffsetMinutes: utcOffsetMinutes,
    registrationDeadline: registrationDeadline,
    place: place,
    description: description,
    distanceKm: distanceKm,
    capacity: capacity,
    registeredCount: registeredCount ?? this.registeredCount,
    waitlistCount: waitlistCount ?? this.waitlistCount,
    attendees: attendees ?? this.attendees,
    rules: rules,
    alliedClubs: alliedClubs,
    club: club,
    organizer: organizer,
    isPrivate: isPrivate,
    participantsPrivate: participantsPrivate,
    externalUrl: externalUrl,
    price: price,
    proDiscount: proDiscount,
    qrEntry: qrEntry,
    cancelled: cancelled ?? this.cancelled,
    cancelledReason: cancelledReason ?? this.cancelledReason,
    routeImageUrl: routeImageUrl,
    photosUrl: photosUrl,
    raffle: raffle != null ? raffle() : this.raffle,
    sponsors: sponsors,
    seriesId: seriesId,
    role: role,
    my: my ?? this.my,
  );
}

/// Repetir la salida cada semana (EVT-005 · «Repetir salida»): cuántas
/// veces en total, contando la primera.
class EventRecurrence {
  const EventRecurrence({this.weeks = 1});

  /// Máximo de salidas de una serie.
  static const maxWeeks = 12;

  final int weeks;

  bool get repeats => weeks > 1;
}

/// Lo que escribe el organizador (EVT-005 y EVT-004). [startsAt] en la hora
/// del lugar ya pasada a UTC.
class EventDraft {
  const EventDraft({
    required this.name,
    required this.sport,
    required this.level,
    required this.startsAt,
    required this.place,
    this.endsAt,
    this.distanceKm,
    this.capacity,
    this.description = '',
    this.rules = const [],
    this.alliedClubIds = const [],
    this.recurrence = const EventRecurrence(),
    this.isPrivate = false,
    this.price = 0,
    this.proDiscount = 0,
    this.externalUrl,
    this.qrEntry = false,
    this.participantsPrivate = false,
    this.sponsors = const [],
    this.clubId,
  });

  final String name;
  final EventSport sport;
  final EventLevel level;
  final DateTime startsAt;
  final DateTime? endsAt;
  final EventPlace place;
  final double? distanceKm;
  final int? capacity;
  final String description;
  final List<String> rules;
  final List<String> alliedClubIds;
  final EventRecurrence recurrence;
  final bool isPrivate;

  /// Solo staff de ELSA (EVT-004).
  final int price;
  final int proDiscount;
  final String? externalUrl;
  final bool qrEntry;
  final bool participantsPrivate;
  final List<EventSponsor> sponsors;

  /// Evento del club (lo crea un administrador).
  final String? clubId;

  /// Usa algo que solo puede poner el staff de ELSA.
  bool get usesElsaFields =>
      price > 0 ||
      proDiscount > 0 ||
      (externalUrl?.isNotEmpty ?? false) ||
      qrEntry ||
      participantsPrivate;
}
