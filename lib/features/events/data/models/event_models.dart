import 'package:json_annotation/json_annotation.dart';

import '../../../../core/domain/cursor_page.dart';
import '../../../../core/domain/person_ref.dart';
import '../../../clubs/domain/entities/club.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_door.dart';
import '../../domain/entities/event_payment.dart';
import '../../domain/entities/event_query.dart';
import '../../domain/entities/event_ticket.dart';
import '../../domain/entities/event_viewer.dart';

part 'event_models.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class EventPersonModel {
  const EventPersonModel({required this.id, required this.name, this.photoUrl});

  factory EventPersonModel.fromJson(Map<String, dynamic> json) =>
      _$EventPersonModelFromJson(json);

  factory EventPersonModel.fromEntity(PersonRef p) =>
      EventPersonModel(id: p.id, name: p.name, photoUrl: p.photoUrl);

  final String id;
  final String name;
  final String? photoUrl;

  Map<String, dynamic> toJson() => _$EventPersonModelToJson(this);

  PersonRef toEntity() => PersonRef(id: id, name: name, photoUrl: photoUrl);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class EventClubModel {
  const EventClubModel({required this.id, required this.name, this.logoUrl});

  factory EventClubModel.fromJson(Map<String, dynamic> json) =>
      _$EventClubModelFromJson(json);

  factory EventClubModel.fromEntity(ClubRef c) =>
      EventClubModel(id: c.id, name: c.name, logoUrl: c.logoUrl);

  final String id;
  final String name;
  final String? logoUrl;

  Map<String, dynamic> toJson() => _$EventClubModelToJson(this);

  ClubRef toEntity() => ClubRef(id: id, name: name, logoUrl: logoUrl);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class EventPlaceModel {
  const EventPlaceModel({this.name = '', this.address = '', this.city = ''});

  factory EventPlaceModel.fromJson(Map<String, dynamic> json) =>
      _$EventPlaceModelFromJson(json);

  factory EventPlaceModel.fromEntity(EventPlace p) =>
      EventPlaceModel(name: p.name, address: p.address, city: p.city);

  final String name;
  final String address;
  final String city;

  Map<String, dynamic> toJson() => _$EventPlaceModelToJson(this);

  EventPlace toEntity() => EventPlace(name: name, address: address, city: city);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class EventSponsorModel {
  const EventSponsorModel({required this.id, required this.name, this.logoUrl});

  factory EventSponsorModel.fromJson(Map<String, dynamic> json) =>
      _$EventSponsorModelFromJson(json);

  factory EventSponsorModel.fromEntity(EventSponsor s) =>
      EventSponsorModel(id: s.id, name: s.name, logoUrl: s.logoUrl);

  final String id;
  final String name;
  final String? logoUrl;

  Map<String, dynamic> toJson() => _$EventSponsorModelToJson(this);

  EventSponsor toEntity() => EventSponsor(id: id, name: name, logoUrl: logoUrl);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RaffleWinnerModel {
  const RaffleWinnerModel({
    required this.position,
    required this.person,
    required this.prize,
  });

  factory RaffleWinnerModel.fromJson(Map<String, dynamic> json) =>
      _$RaffleWinnerModelFromJson(json);

  final int position;
  final EventPersonModel person;
  final String prize;

  Map<String, dynamic> toJson() => _$RaffleWinnerModelToJson(this);

  RaffleWinner toEntity() =>
      RaffleWinner(position: position, person: person.toEntity(), prize: prize);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class EventRaffleModel {
  const EventRaffleModel({
    required this.prize,
    required this.closesAt,
    this.participants = 0,
    this.block,
    this.winners = const [],
    this.seed,
  });

  factory EventRaffleModel.fromJson(Map<String, dynamic> json) =>
      _$EventRaffleModelFromJson(json);

  final String prize;
  final DateTime closesAt;
  final int participants;
  final RaffleBlock? block;
  final List<RaffleWinnerModel> winners;
  final String? seed;

  Map<String, dynamic> toJson() => _$EventRaffleModelToJson(this);

  EventRaffle toEntity() => EventRaffle(
    prize: prize,
    closesAt: closesAt,
    participants: participants,
    block: block,
    winners: [for (final w in winners) w.toEntity()],
    seed: seed,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class MyRegistrationModel {
  const MyRegistrationModel({
    this.status = RegistrationStatus.none,
    this.waitlistPosition = 0,
    this.attendance = EventAttendance.unconfirmed,
    this.ticketId,
    this.checkedInAt,
    this.activityRecorded = false,
    this.payment = EventPaymentState.none,
  });

  factory MyRegistrationModel.fromJson(Map<String, dynamic> json) =>
      _$MyRegistrationModelFromJson(json);

  final RegistrationStatus status;
  final int waitlistPosition;
  final EventAttendance attendance;
  final String? ticketId;
  final DateTime? checkedInAt;
  final bool activityRecorded;
  @JsonKey(unknownEnumValue: EventPaymentState.none)
  final EventPaymentState payment;

  Map<String, dynamic> toJson() => _$MyRegistrationModelToJson(this);

  MyRegistrationModel copyWith({
    RegistrationStatus? status,
    int? waitlistPosition,
    EventAttendance? attendance,
    String? Function()? ticketId,
    DateTime? Function()? checkedInAt,
    bool? activityRecorded,
    EventPaymentState? payment,
  }) => MyRegistrationModel(
    status: status ?? this.status,
    waitlistPosition: waitlistPosition ?? this.waitlistPosition,
    attendance: attendance ?? this.attendance,
    ticketId: ticketId != null ? ticketId() : this.ticketId,
    checkedInAt: checkedInAt != null ? checkedInAt() : this.checkedInAt,
    activityRecorded: activityRecorded ?? this.activityRecorded,
    payment: payment ?? this.payment,
  );

  MyRegistration toEntity() => MyRegistration(
    status: status,
    waitlistPosition: waitlistPosition,
    attendance: attendance,
    ticketId: ticketId,
    checkedInAt: checkedInAt,
    activityRecorded: activityRecorded,
    payment: payment,
  );
}

/// Evento como lo ve la persona (con su inscripción y su rol).
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class EventModel {
  const EventModel({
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
    this.place = const EventPlaceModel(),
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
    this.my = const MyRegistrationModel(),
  });

  factory EventModel.fromJson(Map<String, dynamic> json) =>
      _$EventModelFromJson(json);

  final String id;
  final String name;
  final EventSport sport;
  final EventLevel level;
  final EventKind kind;
  final DateTime startsAt;
  final DateTime endsAt;
  final String timeZone;
  final int utcOffsetMinutes;
  final DateTime? registrationDeadline;
  final EventPlaceModel place;
  final String description;
  final double? distanceKm;
  final int? capacity;
  final int registeredCount;
  final int waitlistCount;
  final List<EventPersonModel> attendees;
  final List<String> rules;
  final List<EventClubModel> alliedClubs;
  final EventClubModel? club;
  final EventPersonModel organizer;
  final bool isPrivate;
  final bool participantsPrivate;
  final String? externalUrl;
  final int price;
  final int proDiscount;
  final bool qrEntry;
  final bool cancelled;
  final String cancelledReason;
  final String? routeImageUrl;
  final String? photosUrl;
  final EventRaffleModel? raffle;
  final List<EventSponsorModel> sponsors;
  final String? seriesId;
  final EventRole role;
  final MyRegistrationModel my;

  Map<String, dynamic> toJson() => _$EventModelToJson(this);

  /// Para el simulador: cambia lo que cambia el servidor.
  EventModel copyWith({
    String? name,
    EventSport? sport,
    EventLevel? level,
    DateTime? startsAt,
    DateTime? endsAt,
    EventPlaceModel? place,
    String? description,
    double? Function()? distanceKm,
    int? Function()? capacity,
    int? registeredCount,
    int? waitlistCount,
    List<EventPersonModel>? attendees,
    List<String>? rules,
    List<EventClubModel>? alliedClubs,
    bool? isPrivate,
    bool? participantsPrivate,
    String? Function()? externalUrl,
    int? price,
    int? proDiscount,
    bool? qrEntry,
    bool? cancelled,
    String? cancelledReason,
    List<EventSponsorModel>? sponsors,
    EventRole? role,
    MyRegistrationModel? my,
  }) => EventModel(
    id: id,
    name: name ?? this.name,
    sport: sport ?? this.sport,
    level: level ?? this.level,
    kind: kind,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt ?? this.endsAt,
    timeZone: timeZone,
    utcOffsetMinutes: utcOffsetMinutes,
    registrationDeadline: registrationDeadline,
    place: place ?? this.place,
    description: description ?? this.description,
    distanceKm: distanceKm != null ? distanceKm() : this.distanceKm,
    capacity: capacity != null ? capacity() : this.capacity,
    registeredCount: registeredCount ?? this.registeredCount,
    waitlistCount: waitlistCount ?? this.waitlistCount,
    attendees: attendees ?? this.attendees,
    rules: rules ?? this.rules,
    alliedClubs: alliedClubs ?? this.alliedClubs,
    club: club,
    organizer: organizer,
    isPrivate: isPrivate ?? this.isPrivate,
    participantsPrivate: participantsPrivate ?? this.participantsPrivate,
    externalUrl: externalUrl != null ? externalUrl() : this.externalUrl,
    price: price ?? this.price,
    proDiscount: proDiscount ?? this.proDiscount,
    qrEntry: qrEntry ?? this.qrEntry,
    cancelled: cancelled ?? this.cancelled,
    cancelledReason: cancelledReason ?? this.cancelledReason,
    routeImageUrl: routeImageUrl,
    photosUrl: photosUrl,
    raffle: raffle,
    sponsors: sponsors ?? this.sponsors,
    seriesId: seriesId,
    role: role ?? this.role,
    my: my ?? this.my,
  );

  Event toEntity() => Event(
    id: id,
    name: name,
    sport: sport,
    level: level,
    kind: kind,
    startsAt: startsAt.toUtc(),
    endsAt: endsAt.toUtc(),
    timeZone: timeZone,
    utcOffsetMinutes: utcOffsetMinutes,
    registrationDeadline: registrationDeadline?.toUtc(),
    place: place.toEntity(),
    description: description,
    distanceKm: distanceKm,
    capacity: capacity,
    registeredCount: registeredCount,
    waitlistCount: waitlistCount,
    attendees: [for (final p in attendees) p.toEntity()],
    rules: rules,
    alliedClubs: [for (final c in alliedClubs) c.toEntity()],
    club: club?.toEntity(),
    organizer: organizer.toEntity(),
    isPrivate: isPrivate,
    participantsPrivate: participantsPrivate,
    externalUrl: externalUrl,
    price: price,
    proDiscount: proDiscount,
    qrEntry: qrEntry,
    cancelled: cancelled,
    cancelledReason: cancelledReason,
    routeImageUrl: routeImageUrl,
    photosUrl: photosUrl,
    raffle: raffle?.toEntity(),
    sponsors: [for (final s in sponsors) s.toEntity()],
    seriesId: seriesId,
    role: role,
    my: my.toEntity(),
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class EventPageModel {
  const EventPageModel({
    this.items = const [],
    this.nextCursor,
    this.total = 0,
    this.sportCounts = const {},
    this.cities = const [],
  });

  factory EventPageModel.fromJson(Map<String, dynamic> json) =>
      _$EventPageModelFromJson(json);

  final List<EventModel> items;
  final String? nextCursor;
  final int total;
  final Map<EventSport, int> sportCounts;
  final List<String> cities;

  Map<String, dynamic> toJson() => _$EventPageModelToJson(this);
}

/// `GET /events?…`.
@JsonSerializable(fieldRename: FieldRename.snake)
class EventQueryModel {
  const EventQueryModel({
    this.scope = EventScope.discover,
    this.text = '',
    this.sports = const [],
    this.cities = const [],
    this.from,
    this.to,
    this.sort = EventSort.soonest,
    this.clubId,
    this.cursor,
  });

  factory EventQueryModel.fromJson(Map<String, dynamic> json) =>
      _$EventQueryModelFromJson(json);

  factory EventQueryModel.fromEntity(EventFilter f, {String? cursor}) =>
      EventQueryModel(
        scope: f.scope,
        text: f.text.trim(),
        sports: [...f.sports],
        cities: [...f.cities],
        from: f.from,
        to: f.to,
        sort: f.sort,
        clubId: f.clubId,
        cursor: cursor,
      );

  final EventScope scope;
  final String text;
  final List<EventSport> sports;
  final List<String> cities;
  final DateTime? from;
  final DateTime? to;
  final EventSort sort;
  final String? clubId;
  final String? cursor;

  Map<String, dynamic> toJson() => _$EventQueryModelToJson(this);
}

/// `POST /events` y `PUT /events/{id}`.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class EventRequestModel {
  const EventRequestModel({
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
    this.repeatWeeks = 1,
    this.isPrivate = false,
    this.price = 0,
    this.proDiscount = 0,
    this.externalUrl,
    this.qrEntry = false,
    this.participantsPrivate = false,
    this.sponsors = const [],
    this.clubId,
  });

  factory EventRequestModel.fromJson(Map<String, dynamic> json) =>
      _$EventRequestModelFromJson(json);

  factory EventRequestModel.fromEntity(EventDraft d) => EventRequestModel(
    name: d.name,
    sport: d.sport,
    level: d.level,
    startsAt: d.startsAt.toUtc(),
    endsAt: d.endsAt?.toUtc(),
    place: EventPlaceModel.fromEntity(d.place),
    distanceKm: d.distanceKm,
    capacity: d.capacity,
    description: d.description,
    rules: d.rules,
    alliedClubIds: d.alliedClubIds,
    repeatWeeks: d.recurrence.weeks,
    isPrivate: d.isPrivate,
    price: d.price,
    proDiscount: d.proDiscount,
    externalUrl: d.externalUrl,
    qrEntry: d.qrEntry,
    participantsPrivate: d.participantsPrivate,
    sponsors: [for (final s in d.sponsors) EventSponsorModel.fromEntity(s)],
    clubId: d.clubId,
  );

  final String name;
  final EventSport sport;
  final EventLevel level;
  final DateTime startsAt;
  final DateTime? endsAt;
  final EventPlaceModel place;
  final double? distanceKm;
  final int? capacity;
  final String description;
  final List<String> rules;
  final List<String> alliedClubIds;
  final int repeatWeeks;
  final bool isPrivate;
  final int price;
  final int proDiscount;
  final String? externalUrl;
  final bool qrEntry;
  final bool participantsPrivate;
  final List<EventSponsorModel> sponsors;
  final String? clubId;

  Map<String, dynamic> toJson() => _$EventRequestModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ParticipantsPageModel {
  const ParticipantsPageModel({this.items = const [], this.nextCursor});

  factory ParticipantsPageModel.fromJson(Map<String, dynamic> json) =>
      _$ParticipantsPageModelFromJson(json);

  final List<EventPersonModel> items;
  final String? nextCursor;

  Map<String, dynamic> toJson() => _$ParticipantsPageModelToJson(this);

  CursorPage<PersonRef> toEntity() => CursorPage(
    items: [for (final p in items) p.toEntity()],
    nextCursor: nextCursor,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class EventTicketModel {
  const EventTicketModel({
    required this.id,
    required this.eventId,
    required this.eventName,
    required this.startsAt,
    required this.code,
    this.utcOffsetMinutes = -300,
    this.method = TicketMethod.free,
    this.status = TicketStatus.valid,
    this.usedAt,
    this.eventCancelled = false,
  });

  factory EventTicketModel.fromJson(Map<String, dynamic> json) =>
      _$EventTicketModelFromJson(json);

  final String id;
  final String eventId;
  final String eventName;
  final DateTime startsAt;
  final String code;
  final int utcOffsetMinutes;
  final TicketMethod method;
  final TicketStatus status;
  final DateTime? usedAt;
  final bool eventCancelled;

  Map<String, dynamic> toJson() => _$EventTicketModelToJson(this);

  EventTicket toEntity() => EventTicket(
    id: id,
    eventId: eventId,
    eventName: eventName,
    startsAt: startsAt.toUtc(),
    code: code,
    utcOffsetMinutes: utcOffsetMinutes,
    method: method,
    status: status,
    usedAt: usedAt,
    eventCancelled: eventCancelled,
  );
}

/// Lo que se guarda en el teléfono: las entradas y las listas de la puerta.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class EventsCacheModel {
  const EventsCacheModel({this.tickets = const [], this.doors = const {}});

  factory EventsCacheModel.fromJson(Map<String, dynamic> json) =>
      _$EventsCacheModelFromJson(json);

  final List<EventTicketModel> tickets;
  final Map<String, DoorListModel> doors;

  Map<String, dynamic> toJson() => _$EventsCacheModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class DoorAttendeeModel {
  const DoorAttendeeModel({
    required this.ticketId,
    required this.name,
    this.document = '',
    this.email = '',
    this.method = TicketMethod.free,
    this.status = TicketStatus.valid,
    this.usedAt,
    this.validatedBy,
    this.door,
  });

  factory DoorAttendeeModel.fromJson(Map<String, dynamic> json) =>
      _$DoorAttendeeModelFromJson(json);

  factory DoorAttendeeModel.fromEntity(DoorAttendee a) => DoorAttendeeModel(
    ticketId: a.ticketId,
    name: a.name,
    document: a.document,
    email: a.email,
    method: a.method,
    status: a.status,
    usedAt: a.usedAt,
    validatedBy: a.validatedBy,
    door: a.door,
  );

  final String ticketId;
  final String name;
  final String document;
  final String email;
  final TicketMethod method;
  final TicketStatus status;
  final DateTime? usedAt;
  final String? validatedBy;
  final String? door;

  Map<String, dynamic> toJson() => _$DoorAttendeeModelToJson(this);

  DoorAttendee toEntity() => DoorAttendee(
    ticketId: ticketId,
    name: name,
    document: document,
    email: email,
    method: method,
    status: status,
    usedAt: usedAt,
    validatedBy: validatedBy,
    door: door,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class DoorListModel {
  const DoorListModel({required this.eventId, this.attendees = const []});

  factory DoorListModel.fromJson(Map<String, dynamic> json) =>
      _$DoorListModelFromJson(json);

  final String eventId;
  final List<DoorAttendeeModel> attendees;

  Map<String, dynamic> toJson() => _$DoorListModelToJson(this);

  DoorList toEntity({bool offline = false}) => DoorList(
    eventId: eventId,
    attendees: [for (final a in attendees) a.toEntity()],
    offline: offline,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class CheckInResultModel {
  const CheckInResultModel({required this.outcome, this.attendee});

  factory CheckInResultModel.fromJson(Map<String, dynamic> json) =>
      _$CheckInResultModelFromJson(json);

  final CheckInOutcome outcome;
  final DoorAttendeeModel? attendee;

  Map<String, dynamic> toJson() => _$CheckInResultModelToJson(this);

  CheckInResult toEntity() =>
      CheckInResult(outcome: outcome, attendee: attendee?.toEntity());
}

@JsonSerializable(fieldRename: FieldRename.snake)
class EventPaymentRowModel {
  const EventPaymentRowModel({
    required this.id,
    required this.name,
    required this.status,
    required this.method,
    this.amount = 0,
    this.registeredBy,
    this.proDiscount = 0,
  });

  factory EventPaymentRowModel.fromJson(Map<String, dynamic> json) =>
      _$EventPaymentRowModelFromJson(json);

  final String id;
  final String name;
  final PaymentStatus status;
  final TicketMethod method;
  final int amount;
  final String? registeredBy;
  final int proDiscount;

  Map<String, dynamic> toJson() => _$EventPaymentRowModelToJson(this);

  EventPaymentRow toEntity() => EventPaymentRow(
    id: id,
    name: name,
    status: status,
    method: method,
    amount: amount,
    registeredBy: registeredBy,
    proDiscount: proDiscount,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class EventPaymentsModel {
  const EventPaymentsModel({this.rows = const []});

  factory EventPaymentsModel.fromJson(Map<String, dynamic> json) =>
      _$EventPaymentsModelFromJson(json);

  final List<EventPaymentRowModel> rows;

  Map<String, dynamic> toJson() => _$EventPaymentsModelToJson(this);

  /// Los totales salen de las filas.
  EventPayments toEntity() {
    final approved = [...rows.where((r) => r.status == PaymentStatus.approved)];
    return EventPayments(
      approved: approved.length,
      total: approved.fold(0, (a, r) => a + r.amount),
      pending: rows.where((r) => r.status == PaymentStatus.pending).length,
      review: rows.where((r) => r.status == PaymentStatus.review).length,
      rows: [for (final r in rows) r.toEntity()],
    );
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class AttendeeRequestModel {
  const AttendeeRequestModel({
    required this.contact,
    this.name = '',
    this.method = TicketMethod.cash,
  });

  factory AttendeeRequestModel.fromJson(Map<String, dynamic> json) =>
      _$AttendeeRequestModelFromJson(json);

  factory AttendeeRequestModel.fromEntity(AttendeeDraft d) =>
      AttendeeRequestModel(
        contact: d.contact.trim(),
        name: d.name.trim(),
        method: d.method,
      );

  final String contact;
  final String name;
  final TicketMethod method;

  Map<String, dynamic> toJson() => _$AttendeeRequestModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ReminderStatsModel {
  const ReminderStatsModel({
    this.sent = 0,
    this.openedPercent = 0,
    this.failed = 0,
  });

  factory ReminderStatsModel.fromJson(Map<String, dynamic> json) =>
      _$ReminderStatsModelFromJson(json);

  final int sent;
  final int openedPercent;
  final int failed;

  Map<String, dynamic> toJson() => _$ReminderStatsModelToJson(this);

  ReminderStats toEntity() =>
      ReminderStats(sent: sent, openedPercent: openedPercent, failed: failed);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class EventViewerModel {
  const EventViewerModel({this.elsaStaff = false});

  factory EventViewerModel.fromJson(Map<String, dynamic> json) =>
      _$EventViewerModelFromJson(json);

  final bool elsaStaff;

  Map<String, dynamic> toJson() => _$EventViewerModelToJson(this);

  EventViewer toEntity() => EventViewer(elsaStaff: elsaStaff);
}
