// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventPersonModel _$EventPersonModelFromJson(Map<String, dynamic> json) =>
    EventPersonModel(
      id: json['id'] as String,
      name: json['name'] as String,
      photoUrl: json['photo_url'] as String?,
    );

Map<String, dynamic> _$EventPersonModelToJson(EventPersonModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'photo_url': instance.photoUrl,
    };

EventClubModel _$EventClubModelFromJson(Map<String, dynamic> json) =>
    EventClubModel(
      id: json['id'] as String,
      name: json['name'] as String,
      logoUrl: json['logo_url'] as String?,
    );

Map<String, dynamic> _$EventClubModelToJson(EventClubModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'logo_url': instance.logoUrl,
    };

EventPlaceModel _$EventPlaceModelFromJson(Map<String, dynamic> json) =>
    EventPlaceModel(
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
    );

Map<String, dynamic> _$EventPlaceModelToJson(EventPlaceModel instance) =>
    <String, dynamic>{
      'name': instance.name,
      'address': instance.address,
      'city': instance.city,
    };

EventSponsorModel _$EventSponsorModelFromJson(Map<String, dynamic> json) =>
    EventSponsorModel(
      id: json['id'] as String,
      name: json['name'] as String,
      logoUrl: json['logo_url'] as String?,
    );

Map<String, dynamic> _$EventSponsorModelToJson(EventSponsorModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'logo_url': instance.logoUrl,
    };

RaffleWinnerModel _$RaffleWinnerModelFromJson(Map<String, dynamic> json) =>
    RaffleWinnerModel(
      position: (json['position'] as num).toInt(),
      person: EventPersonModel.fromJson(json['person'] as Map<String, dynamic>),
      prize: json['prize'] as String,
    );

Map<String, dynamic> _$RaffleWinnerModelToJson(RaffleWinnerModel instance) =>
    <String, dynamic>{
      'position': instance.position,
      'person': instance.person.toJson(),
      'prize': instance.prize,
    };

EventRaffleModel _$EventRaffleModelFromJson(Map<String, dynamic> json) =>
    EventRaffleModel(
      prize: json['prize'] as String,
      closesAt: DateTime.parse(json['closes_at'] as String),
      participants: (json['participants'] as num?)?.toInt() ?? 0,
      block: $enumDecodeNullable(_$RaffleBlockEnumMap, json['block']),
      winners:
          (json['winners'] as List<dynamic>?)
              ?.map(
                (e) => RaffleWinnerModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      seed: json['seed'] as String?,
    );

Map<String, dynamic> _$EventRaffleModelToJson(EventRaffleModel instance) =>
    <String, dynamic>{
      'prize': instance.prize,
      'closes_at': instance.closesAt.toIso8601String(),
      'participants': instance.participants,
      'block': _$RaffleBlockEnumMap[instance.block],
      'winners': instance.winners.map((e) => e.toJson()).toList(),
      'seed': instance.seed,
    };

const _$RaffleBlockEnumMap = {
  RaffleBlock.womenOnly: 'womenOnly',
  RaffleBlock.notRegistered: 'notRegistered',
};

MyRegistrationModel _$MyRegistrationModelFromJson(Map<String, dynamic> json) =>
    MyRegistrationModel(
      status:
          $enumDecodeNullable(_$RegistrationStatusEnumMap, json['status']) ??
          RegistrationStatus.none,
      waitlistPosition: (json['waitlist_position'] as num?)?.toInt() ?? 0,
      attendance:
          $enumDecodeNullable(_$EventAttendanceEnumMap, json['attendance']) ??
          EventAttendance.unconfirmed,
      ticketId: json['ticket_id'] as String?,
      checkedInAt: json['checked_in_at'] == null
          ? null
          : DateTime.parse(json['checked_in_at'] as String),
      activityRecorded: json['activity_recorded'] as bool? ?? false,
      payment:
          $enumDecodeNullable(
            _$EventPaymentStateEnumMap,
            json['payment'],
            unknownValue: EventPaymentState.none,
          ) ??
          EventPaymentState.none,
    );

Map<String, dynamic> _$MyRegistrationModelToJson(
  MyRegistrationModel instance,
) => <String, dynamic>{
  'status': _$RegistrationStatusEnumMap[instance.status]!,
  'waitlist_position': instance.waitlistPosition,
  'attendance': _$EventAttendanceEnumMap[instance.attendance]!,
  'ticket_id': instance.ticketId,
  'checked_in_at': instance.checkedInAt?.toIso8601String(),
  'activity_recorded': instance.activityRecorded,
  'payment': _$EventPaymentStateEnumMap[instance.payment]!,
};

const _$RegistrationStatusEnumMap = {
  RegistrationStatus.none: 'none',
  RegistrationStatus.requested: 'requested',
  RegistrationStatus.registered: 'registered',
  RegistrationStatus.waitlisted: 'waitlisted',
};

const _$EventAttendanceEnumMap = {
  EventAttendance.unconfirmed: 'unconfirmed',
  EventAttendance.going: 'going',
  EventAttendance.notGoing: 'notGoing',
};

const _$EventPaymentStateEnumMap = {
  EventPaymentState.none: 'none',
  EventPaymentState.pending: 'pending',
  EventPaymentState.failed: 'failed',
};

EventModel _$EventModelFromJson(Map<String, dynamic> json) => EventModel(
  id: json['id'] as String,
  name: json['name'] as String,
  sport: $enumDecode(_$EventSportEnumMap, json['sport']),
  startsAt: DateTime.parse(json['starts_at'] as String),
  endsAt: DateTime.parse(json['ends_at'] as String),
  organizer: EventPersonModel.fromJson(
    json['organizer'] as Map<String, dynamic>,
  ),
  level:
      $enumDecodeNullable(_$EventLevelEnumMap, json['level']) ??
      EventLevel.intermediate,
  kind: $enumDecodeNullable(_$EventKindEnumMap, json['kind']) ?? EventKind.ride,
  timeZone: json['time_zone'] as String? ?? 'America/Bogota',
  utcOffsetMinutes: (json['utc_offset_minutes'] as num?)?.toInt() ?? -300,
  registrationDeadline: json['registration_deadline'] == null
      ? null
      : DateTime.parse(json['registration_deadline'] as String),
  place: json['place'] == null
      ? const EventPlaceModel()
      : EventPlaceModel.fromJson(json['place'] as Map<String, dynamic>),
  description: json['description'] as String? ?? '',
  distanceKm: (json['distance_km'] as num?)?.toDouble(),
  capacity: (json['capacity'] as num?)?.toInt(),
  registeredCount: (json['registered_count'] as num?)?.toInt() ?? 0,
  waitlistCount: (json['waitlist_count'] as num?)?.toInt() ?? 0,
  attendees:
      (json['attendees'] as List<dynamic>?)
          ?.map((e) => EventPersonModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  rules:
      (json['rules'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  alliedClubs:
      (json['allied_clubs'] as List<dynamic>?)
          ?.map((e) => EventClubModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  club: json['club'] == null
      ? null
      : EventClubModel.fromJson(json['club'] as Map<String, dynamic>),
  isPrivate: json['is_private'] as bool? ?? false,
  participantsPrivate: json['participants_private'] as bool? ?? false,
  externalUrl: json['external_url'] as String?,
  price: (json['price'] as num?)?.toInt() ?? 0,
  proDiscount: (json['pro_discount'] as num?)?.toInt() ?? 0,
  qrEntry: json['qr_entry'] as bool? ?? false,
  cancelled: json['cancelled'] as bool? ?? false,
  cancelledReason: json['cancelled_reason'] as String? ?? '',
  routeImageUrl: json['route_image_url'] as String?,
  photosUrl: json['photos_url'] as String?,
  raffle: json['raffle'] == null
      ? null
      : EventRaffleModel.fromJson(json['raffle'] as Map<String, dynamic>),
  sponsors:
      (json['sponsors'] as List<dynamic>?)
          ?.map((e) => EventSponsorModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  seriesId: json['series_id'] as String?,
  role: $enumDecodeNullable(_$EventRoleEnumMap, json['role']) ?? EventRole.none,
  my: json['my'] == null
      ? const MyRegistrationModel()
      : MyRegistrationModel.fromJson(json['my'] as Map<String, dynamic>),
);

Map<String, dynamic> _$EventModelToJson(EventModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sport': _$EventSportEnumMap[instance.sport]!,
      'level': _$EventLevelEnumMap[instance.level]!,
      'kind': _$EventKindEnumMap[instance.kind]!,
      'starts_at': instance.startsAt.toIso8601String(),
      'ends_at': instance.endsAt.toIso8601String(),
      'time_zone': instance.timeZone,
      'utc_offset_minutes': instance.utcOffsetMinutes,
      'registration_deadline': instance.registrationDeadline?.toIso8601String(),
      'place': instance.place.toJson(),
      'description': instance.description,
      'distance_km': instance.distanceKm,
      'capacity': instance.capacity,
      'registered_count': instance.registeredCount,
      'waitlist_count': instance.waitlistCount,
      'attendees': instance.attendees.map((e) => e.toJson()).toList(),
      'rules': instance.rules,
      'allied_clubs': instance.alliedClubs.map((e) => e.toJson()).toList(),
      'club': instance.club?.toJson(),
      'organizer': instance.organizer.toJson(),
      'is_private': instance.isPrivate,
      'participants_private': instance.participantsPrivate,
      'external_url': instance.externalUrl,
      'price': instance.price,
      'pro_discount': instance.proDiscount,
      'qr_entry': instance.qrEntry,
      'cancelled': instance.cancelled,
      'cancelled_reason': instance.cancelledReason,
      'route_image_url': instance.routeImageUrl,
      'photos_url': instance.photosUrl,
      'raffle': instance.raffle?.toJson(),
      'sponsors': instance.sponsors.map((e) => e.toJson()).toList(),
      'series_id': instance.seriesId,
      'role': _$EventRoleEnumMap[instance.role]!,
      'my': instance.my.toJson(),
    };

const _$EventSportEnumMap = {
  EventSport.cycling: 'cycling',
  EventSport.running: 'running',
  EventSport.swimming: 'swimming',
  EventSport.mtb: 'mtb',
};

const _$EventLevelEnumMap = {
  EventLevel.beginner: 'beginner',
  EventLevel.intermediate: 'intermediate',
  EventLevel.advanced: 'advanced',
};

const _$EventKindEnumMap = {
  EventKind.ride: 'ride',
  EventKind.official: 'official',
};

const _$EventRoleEnumMap = {
  EventRole.none: 'none',
  EventRole.organizer: 'organizer',
  EventRole.staff: 'staff',
};

EventPageModel _$EventPageModelFromJson(
  Map<String, dynamic> json,
) => EventPageModel(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => EventModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  nextCursor: json['next_cursor'] as String?,
  total: (json['total'] as num?)?.toInt() ?? 0,
  sportCounts:
      (json['sport_counts'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry($enumDecode(_$EventSportEnumMap, k), (e as num).toInt()),
      ) ??
      const {},
  cities:
      (json['cities'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$EventPageModelToJson(EventPageModel instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'next_cursor': instance.nextCursor,
      'total': instance.total,
      'sport_counts': instance.sportCounts.map(
        (k, e) => MapEntry(_$EventSportEnumMap[k]!, e),
      ),
      'cities': instance.cities,
    };

EventQueryModel _$EventQueryModelFromJson(
  Map<String, dynamic> json,
) => EventQueryModel(
  scope:
      $enumDecodeNullable(_$EventScopeEnumMap, json['scope']) ??
      EventScope.discover,
  text: json['text'] as String? ?? '',
  sports:
      (json['sports'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$EventSportEnumMap, e))
          .toList() ??
      const [],
  cities:
      (json['cities'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  from: json['from'] == null ? null : DateTime.parse(json['from'] as String),
  to: json['to'] == null ? null : DateTime.parse(json['to'] as String),
  sort:
      $enumDecodeNullable(_$EventSortEnumMap, json['sort']) ??
      EventSort.soonest,
  clubId: json['club_id'] as String?,
  cursor: json['cursor'] as String?,
);

Map<String, dynamic> _$EventQueryModelToJson(EventQueryModel instance) =>
    <String, dynamic>{
      'scope': _$EventScopeEnumMap[instance.scope]!,
      'text': instance.text,
      'sports': instance.sports.map((e) => _$EventSportEnumMap[e]!).toList(),
      'cities': instance.cities,
      'from': instance.from?.toIso8601String(),
      'to': instance.to?.toIso8601String(),
      'sort': _$EventSortEnumMap[instance.sort]!,
      'club_id': instance.clubId,
      'cursor': instance.cursor,
    };

const _$EventScopeEnumMap = {
  EventScope.discover: 'discover',
  EventScope.mine: 'mine',
  EventScope.past: 'past',
};

const _$EventSortEnumMap = {
  EventSort.soonest: 'soonest',
  EventSort.popular: 'popular',
};

EventRequestModel _$EventRequestModelFromJson(Map<String, dynamic> json) =>
    EventRequestModel(
      name: json['name'] as String,
      sport: $enumDecode(_$EventSportEnumMap, json['sport']),
      level: $enumDecode(_$EventLevelEnumMap, json['level']),
      startsAt: DateTime.parse(json['starts_at'] as String),
      place: EventPlaceModel.fromJson(json['place'] as Map<String, dynamic>),
      endsAt: json['ends_at'] == null
          ? null
          : DateTime.parse(json['ends_at'] as String),
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
      capacity: (json['capacity'] as num?)?.toInt(),
      description: json['description'] as String? ?? '',
      rules:
          (json['rules'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      alliedClubIds:
          (json['allied_club_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      repeatWeeks: (json['repeat_weeks'] as num?)?.toInt() ?? 1,
      isPrivate: json['is_private'] as bool? ?? false,
      price: (json['price'] as num?)?.toInt() ?? 0,
      proDiscount: (json['pro_discount'] as num?)?.toInt() ?? 0,
      externalUrl: json['external_url'] as String?,
      qrEntry: json['qr_entry'] as bool? ?? false,
      participantsPrivate: json['participants_private'] as bool? ?? false,
      sponsors:
          (json['sponsors'] as List<dynamic>?)
              ?.map(
                (e) => EventSponsorModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      clubId: json['club_id'] as String?,
    );

Map<String, dynamic> _$EventRequestModelToJson(EventRequestModel instance) =>
    <String, dynamic>{
      'name': instance.name,
      'sport': _$EventSportEnumMap[instance.sport]!,
      'level': _$EventLevelEnumMap[instance.level]!,
      'starts_at': instance.startsAt.toIso8601String(),
      'ends_at': instance.endsAt?.toIso8601String(),
      'place': instance.place.toJson(),
      'distance_km': instance.distanceKm,
      'capacity': instance.capacity,
      'description': instance.description,
      'rules': instance.rules,
      'allied_club_ids': instance.alliedClubIds,
      'repeat_weeks': instance.repeatWeeks,
      'is_private': instance.isPrivate,
      'price': instance.price,
      'pro_discount': instance.proDiscount,
      'external_url': instance.externalUrl,
      'qr_entry': instance.qrEntry,
      'participants_private': instance.participantsPrivate,
      'sponsors': instance.sponsors.map((e) => e.toJson()).toList(),
      'club_id': instance.clubId,
    };

ParticipantsPageModel _$ParticipantsPageModelFromJson(
  Map<String, dynamic> json,
) => ParticipantsPageModel(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => EventPersonModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  nextCursor: json['next_cursor'] as String?,
);

Map<String, dynamic> _$ParticipantsPageModelToJson(
  ParticipantsPageModel instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'next_cursor': instance.nextCursor,
};

EventTicketModel _$EventTicketModelFromJson(Map<String, dynamic> json) =>
    EventTicketModel(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      eventName: json['event_name'] as String,
      startsAt: DateTime.parse(json['starts_at'] as String),
      code: json['code'] as String,
      utcOffsetMinutes: (json['utc_offset_minutes'] as num?)?.toInt() ?? -300,
      method:
          $enumDecodeNullable(_$TicketMethodEnumMap, json['method']) ??
          TicketMethod.free,
      status:
          $enumDecodeNullable(_$TicketStatusEnumMap, json['status']) ??
          TicketStatus.valid,
      usedAt: json['used_at'] == null
          ? null
          : DateTime.parse(json['used_at'] as String),
      eventCancelled: json['event_cancelled'] as bool? ?? false,
    );

Map<String, dynamic> _$EventTicketModelToJson(EventTicketModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'event_id': instance.eventId,
      'event_name': instance.eventName,
      'starts_at': instance.startsAt.toIso8601String(),
      'code': instance.code,
      'utc_offset_minutes': instance.utcOffsetMinutes,
      'method': _$TicketMethodEnumMap[instance.method]!,
      'status': _$TicketStatusEnumMap[instance.status]!,
      'used_at': instance.usedAt?.toIso8601String(),
      'event_cancelled': instance.eventCancelled,
    };

const _$TicketMethodEnumMap = {
  TicketMethod.free: 'free',
  TicketMethod.online: 'online',
  TicketMethod.cash: 'cash',
  TicketMethod.courtesy: 'courtesy',
};

const _$TicketStatusEnumMap = {
  TicketStatus.valid: 'valid',
  TicketStatus.used: 'used',
  TicketStatus.voided: 'voided',
};

EventsCacheModel _$EventsCacheModelFromJson(Map<String, dynamic> json) =>
    EventsCacheModel(
      tickets:
          (json['tickets'] as List<dynamic>?)
              ?.map((e) => EventTicketModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      doors:
          (json['doors'] as Map<String, dynamic>?)?.map(
            (k, e) =>
                MapEntry(k, DoorListModel.fromJson(e as Map<String, dynamic>)),
          ) ??
          const {},
    );

Map<String, dynamic> _$EventsCacheModelToJson(EventsCacheModel instance) =>
    <String, dynamic>{
      'tickets': instance.tickets.map((e) => e.toJson()).toList(),
      'doors': instance.doors.map((k, e) => MapEntry(k, e.toJson())),
    };

DoorAttendeeModel _$DoorAttendeeModelFromJson(Map<String, dynamic> json) =>
    DoorAttendeeModel(
      ticketId: json['ticket_id'] as String,
      name: json['name'] as String,
      document: json['document'] as String? ?? '',
      email: json['email'] as String? ?? '',
      method:
          $enumDecodeNullable(_$TicketMethodEnumMap, json['method']) ??
          TicketMethod.free,
      status:
          $enumDecodeNullable(_$TicketStatusEnumMap, json['status']) ??
          TicketStatus.valid,
      usedAt: json['used_at'] == null
          ? null
          : DateTime.parse(json['used_at'] as String),
      validatedBy: json['validated_by'] as String?,
      door: json['door'] as String?,
    );

Map<String, dynamic> _$DoorAttendeeModelToJson(DoorAttendeeModel instance) =>
    <String, dynamic>{
      'ticket_id': instance.ticketId,
      'name': instance.name,
      'document': instance.document,
      'email': instance.email,
      'method': _$TicketMethodEnumMap[instance.method]!,
      'status': _$TicketStatusEnumMap[instance.status]!,
      'used_at': instance.usedAt?.toIso8601String(),
      'validated_by': instance.validatedBy,
      'door': instance.door,
    };

DoorListModel _$DoorListModelFromJson(Map<String, dynamic> json) =>
    DoorListModel(
      eventId: json['event_id'] as String,
      attendees:
          (json['attendees'] as List<dynamic>?)
              ?.map(
                (e) => DoorAttendeeModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

Map<String, dynamic> _$DoorListModelToJson(DoorListModel instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'attendees': instance.attendees.map((e) => e.toJson()).toList(),
    };

CheckInResultModel _$CheckInResultModelFromJson(Map<String, dynamic> json) =>
    CheckInResultModel(
      outcome: $enumDecode(_$CheckInOutcomeEnumMap, json['outcome']),
      attendee: json['attendee'] == null
          ? null
          : DoorAttendeeModel.fromJson(
              json['attendee'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$CheckInResultModelToJson(CheckInResultModel instance) =>
    <String, dynamic>{
      'outcome': _$CheckInOutcomeEnumMap[instance.outcome]!,
      'attendee': instance.attendee?.toJson(),
    };

const _$CheckInOutcomeEnumMap = {
  CheckInOutcome.valid: 'valid',
  CheckInOutcome.alreadyUsed: 'alreadyUsed',
  CheckInOutcome.invalid: 'invalid',
  CheckInOutcome.notFound: 'notFound',
  CheckInOutcome.noQr: 'noQr',
};

EventPaymentRowModel _$EventPaymentRowModelFromJson(
  Map<String, dynamic> json,
) => EventPaymentRowModel(
  id: json['id'] as String,
  name: json['name'] as String,
  status: $enumDecode(_$PaymentStatusEnumMap, json['status']),
  method: $enumDecode(_$TicketMethodEnumMap, json['method']),
  amount: (json['amount'] as num?)?.toInt() ?? 0,
  registeredBy: json['registered_by'] as String?,
  proDiscount: (json['pro_discount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$EventPaymentRowModelToJson(
  EventPaymentRowModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'status': _$PaymentStatusEnumMap[instance.status]!,
  'method': _$TicketMethodEnumMap[instance.method]!,
  'amount': instance.amount,
  'registered_by': instance.registeredBy,
  'pro_discount': instance.proDiscount,
};

const _$PaymentStatusEnumMap = {
  PaymentStatus.approved: 'approved',
  PaymentStatus.pending: 'pending',
  PaymentStatus.expired: 'expired',
  PaymentStatus.review: 'review',
};

EventPaymentsModel _$EventPaymentsModelFromJson(Map<String, dynamic> json) =>
    EventPaymentsModel(
      rows:
          (json['rows'] as List<dynamic>?)
              ?.map(
                (e) => EventPaymentRowModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

Map<String, dynamic> _$EventPaymentsModelToJson(EventPaymentsModel instance) =>
    <String, dynamic>{'rows': instance.rows.map((e) => e.toJson()).toList()};

AttendeeRequestModel _$AttendeeRequestModelFromJson(
  Map<String, dynamic> json,
) => AttendeeRequestModel(
  contact: json['contact'] as String,
  name: json['name'] as String? ?? '',
  method:
      $enumDecodeNullable(_$TicketMethodEnumMap, json['method']) ??
      TicketMethod.cash,
);

Map<String, dynamic> _$AttendeeRequestModelToJson(
  AttendeeRequestModel instance,
) => <String, dynamic>{
  'contact': instance.contact,
  'name': instance.name,
  'method': _$TicketMethodEnumMap[instance.method]!,
};

ReminderStatsModel _$ReminderStatsModelFromJson(Map<String, dynamic> json) =>
    ReminderStatsModel(
      sent: (json['sent'] as num?)?.toInt() ?? 0,
      openedPercent: (json['opened_percent'] as num?)?.toInt() ?? 0,
      failed: (json['failed'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ReminderStatsModelToJson(ReminderStatsModel instance) =>
    <String, dynamic>{
      'sent': instance.sent,
      'opened_percent': instance.openedPercent,
      'failed': instance.failed,
    };

EventViewerModel _$EventViewerModelFromJson(Map<String, dynamic> json) =>
    EventViewerModel(elsaStaff: json['elsa_staff'] as bool? ?? false);

Map<String, dynamic> _$EventViewerModelToJson(EventViewerModel instance) =>
    <String, dynamic>{'elsa_staff': instance.elsaStaff};
