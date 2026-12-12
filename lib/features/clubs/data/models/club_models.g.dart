// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'club_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClubPersonModel _$ClubPersonModelFromJson(Map<String, dynamic> json) =>
    ClubPersonModel(
      id: json['id'] as String,
      name: json['name'] as String,
      photoUrl: json['photo_url'] as String?,
    );

Map<String, dynamic> _$ClubPersonModelToJson(ClubPersonModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'photo_url': instance.photoUrl,
    };

ClubModel _$ClubModelFromJson(Map<String, dynamic> json) => ClubModel(
  id: json['id'] as String,
  name: json['name'] as String,
  sport:
      $enumDecodeNullable(_$ClubSportEnumMap, json['sport']) ??
      ClubSport.cycling,
  visibility:
      $enumDecodeNullable(_$ClubVisibilityEnumMap, json['visibility']) ??
      ClubVisibility.public,
  description: json['description'] as String? ?? '',
  city: json['city'] as String? ?? '',
  logoUrl: json['logo_url'] as String?,
  memberCount: (json['member_count'] as num?)?.toInt() ?? 0,
  adminCount: (json['admin_count'] as num?)?.toInt() ?? 1,
  standing:
      $enumDecodeNullable(_$ClubStandingEnumMap, json['standing']) ??
      ClubStanding.none,
  role: $enumDecodeNullable(_$ClubRoleEnumMap, json['role']) ?? ClubRole.member,
  pendingRequests: (json['pending_requests'] as num?)?.toInt() ?? 0,
  attendedEvents: (json['attended_events'] as num?)?.toInt() ?? 0,
  benefitsAvailable: (json['benefits_available'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ClubModelToJson(ClubModel instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'sport': _$ClubSportEnumMap[instance.sport]!,
  'visibility': _$ClubVisibilityEnumMap[instance.visibility]!,
  'description': instance.description,
  'city': instance.city,
  'logo_url': instance.logoUrl,
  'member_count': instance.memberCount,
  'admin_count': instance.adminCount,
  'standing': _$ClubStandingEnumMap[instance.standing]!,
  'role': _$ClubRoleEnumMap[instance.role]!,
  'pending_requests': instance.pendingRequests,
  'attended_events': instance.attendedEvents,
  'benefits_available': instance.benefitsAvailable,
};

const _$ClubSportEnumMap = {
  ClubSport.cycling: 'cycling',
  ClubSport.running: 'running',
};

const _$ClubVisibilityEnumMap = {
  ClubVisibility.public: 'public',
  ClubVisibility.private: 'private',
};

const _$ClubStandingEnumMap = {
  ClubStanding.none: 'none',
  ClubStanding.requested: 'requested',
  ClubStanding.rejected: 'rejected',
  ClubStanding.member: 'member',
};

const _$ClubRoleEnumMap = {ClubRole.member: 'member', ClubRole.admin: 'admin'};

ClubPageModel _$ClubPageModelFromJson(Map<String, dynamic> json) =>
    ClubPageModel(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => ClubModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      nextCursor: json['next_cursor'] as String?,
    );

Map<String, dynamic> _$ClubPageModelToJson(ClubPageModel instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'next_cursor': instance.nextCursor,
    };

ClubRequestModel _$ClubRequestModelFromJson(Map<String, dynamic> json) =>
    ClubRequestModel(
      name: json['name'] as String,
      description: json['description'] as String,
      city: json['city'] as String,
      sport: $enumDecode(_$ClubSportEnumMap, json['sport']),
      visibility: $enumDecode(_$ClubVisibilityEnumMap, json['visibility']),
      logoUrl: json['logo_url'] as String?,
    );

Map<String, dynamic> _$ClubRequestModelToJson(ClubRequestModel instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
      'city': instance.city,
      'sport': _$ClubSportEnumMap[instance.sport]!,
      'visibility': _$ClubVisibilityEnumMap[instance.visibility]!,
      'logo_url': instance.logoUrl,
    };

ClubMemberModel _$ClubMemberModelFromJson(
  Map<String, dynamic> json,
) => ClubMemberModel(
  person: ClubPersonModel.fromJson(json['person'] as Map<String, dynamic>),
  role: $enumDecodeNullable(_$ClubRoleEnumMap, json['role']) ?? ClubRole.member,
);

Map<String, dynamic> _$ClubMemberModelToJson(ClubMemberModel instance) =>
    <String, dynamic>{
      'person': instance.person.toJson(),
      'role': _$ClubRoleEnumMap[instance.role]!,
    };

ClubMemberPageModel _$ClubMemberPageModelFromJson(Map<String, dynamic> json) =>
    ClubMemberPageModel(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => ClubMemberModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      nextCursor: json['next_cursor'] as String?,
    );

Map<String, dynamic> _$ClubMemberPageModelToJson(
  ClubMemberPageModel instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'next_cursor': instance.nextCursor,
};

JoinRequestModel _$JoinRequestModelFromJson(Map<String, dynamic> json) =>
    JoinRequestModel(
      id: json['id'] as String,
      person: ClubPersonModel.fromJson(json['person'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$JoinRequestModelToJson(JoinRequestModel instance) =>
    <String, dynamic>{'id': instance.id, 'person': instance.person.toJson()};

ClubEventModel _$ClubEventModelFromJson(Map<String, dynamic> json) =>
    ClubEventModel(
      id: json['id'] as String,
      clubId: json['club_id'] as String,
      name: json['name'] as String,
      startsAt: DateTime.parse(json['starts_at'] as String),
      place: json['place'] as String,
      description: json['description'] as String? ?? '',
      attendees:
          (json['attendees'] as List<dynamic>?)
              ?.map((e) => ClubPersonModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      attendeeCount: (json['attendee_count'] as num?)?.toInt() ?? 0,
      attendance:
          $enumDecodeNullable(_$ClubAttendanceEnumMap, json['attendance']) ??
          ClubAttendance.none,
    );

Map<String, dynamic> _$ClubEventModelToJson(ClubEventModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'club_id': instance.clubId,
      'name': instance.name,
      'starts_at': instance.startsAt.toIso8601String(),
      'place': instance.place,
      'description': instance.description,
      'attendees': instance.attendees.map((e) => e.toJson()).toList(),
      'attendee_count': instance.attendeeCount,
      'attendance': _$ClubAttendanceEnumMap[instance.attendance]!,
    };

const _$ClubAttendanceEnumMap = {
  ClubAttendance.none: 'none',
  ClubAttendance.going: 'going',
  ClubAttendance.notGoing: 'notGoing',
};

ClubEventRequestModel _$ClubEventRequestModelFromJson(
  Map<String, dynamic> json,
) => ClubEventRequestModel(
  name: json['name'] as String,
  startsAt: DateTime.parse(json['starts_at'] as String),
  place: json['place'] as String,
  description: json['description'] as String,
);

Map<String, dynamic> _$ClubEventRequestModelToJson(
  ClubEventRequestModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'starts_at': instance.startsAt.toIso8601String(),
  'place': instance.place,
  'description': instance.description,
};

ClubChallengeModel _$ClubChallengeModelFromJson(Map<String, dynamic> json) =>
    ClubChallengeModel(
      id: json['id'] as String,
      clubId: json['club_id'] as String,
      metric: $enumDecode(_$ClubChallengeMetricEnumMap, json['metric']),
      groupGoal: (json['group_goal'] as num).toInt(),
      personalGoal: (json['personal_goal'] as num?)?.toInt(),
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
      description: json['description'] as String? ?? '',
      myProgress: (json['my_progress'] as num?)?.toInt() ?? 0,
      groupProgress: (json['group_progress'] as num?)?.toInt() ?? 0,
      joined: json['joined'] as bool? ?? false,
      sport:
          $enumDecodeNullable(_$ClubSportEnumMap, json['sport']) ??
          ClubSport.cycling,
    );

Map<String, dynamic> _$ClubChallengeModelToJson(ClubChallengeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'club_id': instance.clubId,
      'metric': _$ClubChallengeMetricEnumMap[instance.metric]!,
      'group_goal': instance.groupGoal,
      'personal_goal': instance.personalGoal,
      'start': instance.start.toIso8601String(),
      'end': instance.end.toIso8601String(),
      'description': instance.description,
      'my_progress': instance.myProgress,
      'group_progress': instance.groupProgress,
      'joined': instance.joined,
      'sport': _$ClubSportEnumMap[instance.sport]!,
    };

const _$ClubChallengeMetricEnumMap = {
  ClubChallengeMetric.time: 'time',
  ClubChallengeMetric.distance: 'distance',
  ClubChallengeMetric.elevation: 'elevation',
};

ClubChallengeRequestModel _$ClubChallengeRequestModelFromJson(
  Map<String, dynamic> json,
) => ClubChallengeRequestModel(
  description: json['description'] as String,
  start: DateTime.parse(json['start'] as String),
  end: DateTime.parse(json['end'] as String),
  metric: $enumDecode(_$ClubChallengeMetricEnumMap, json['metric']),
  goal: (json['goal'] as num).toInt(),
);

Map<String, dynamic> _$ClubChallengeRequestModelToJson(
  ClubChallengeRequestModel instance,
) => <String, dynamic>{
  'description': instance.description,
  'start': instance.start.toIso8601String(),
  'end': instance.end.toIso8601String(),
  'metric': _$ClubChallengeMetricEnumMap[instance.metric]!,
  'goal': instance.goal,
};

ClubHighlightModel _$ClubHighlightModelFromJson(Map<String, dynamic> json) =>
    ClubHighlightModel(
      id: json['id'] as String,
      clubId: json['club_id'] as String,
      kind: $enumDecode(_$ClubHighlightKindEnumMap, json['kind']),
      text: json['text'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      photoUrl: json['photo_url'] as String?,
      pinned: json['pinned'] as bool? ?? false,
    );

Map<String, dynamic> _$ClubHighlightModelToJson(ClubHighlightModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'club_id': instance.clubId,
      'kind': _$ClubHighlightKindEnumMap[instance.kind]!,
      'text': instance.text,
      'created_at': instance.createdAt.toIso8601String(),
      'photo_url': instance.photoUrl,
      'pinned': instance.pinned,
    };

const _$ClubHighlightKindEnumMap = {
  ClubHighlightKind.text: 'text',
  ClubHighlightKind.photo: 'photo',
  ClubHighlightKind.route: 'route',
};

ClubHighlightPageModel _$ClubHighlightPageModelFromJson(
  Map<String, dynamic> json,
) => ClubHighlightPageModel(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => ClubHighlightModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  nextCursor: json['next_cursor'] as String?,
);

Map<String, dynamic> _$ClubHighlightPageModelToJson(
  ClubHighlightPageModel instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'next_cursor': instance.nextCursor,
};

ClubHighlightRequestModel _$ClubHighlightRequestModelFromJson(
  Map<String, dynamic> json,
) => ClubHighlightRequestModel(
  kind: $enumDecode(_$ClubHighlightKindEnumMap, json['kind']),
  text: json['text'] as String,
  pinned: json['pinned'] as bool? ?? false,
  mediaUrl: json['media_url'] as String?,
);

Map<String, dynamic> _$ClubHighlightRequestModelToJson(
  ClubHighlightRequestModel instance,
) => <String, dynamic>{
  'kind': _$ClubHighlightKindEnumMap[instance.kind]!,
  'text': instance.text,
  'pinned': instance.pinned,
  'media_url': instance.mediaUrl,
};

ClubMessageModel _$ClubMessageModelFromJson(Map<String, dynamic> json) =>
    ClubMessageModel(
      id: json['id'] as String,
      author: ClubPersonModel.fromJson(json['author'] as Map<String, dynamic>),
      text: json['text'] as String,
      sentAt: DateTime.parse(json['sent_at'] as String),
    );

Map<String, dynamic> _$ClubMessageModelToJson(ClubMessageModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'author': instance.author.toJson(),
      'text': instance.text,
      'sent_at': instance.sentAt.toIso8601String(),
    };

ClubBenefitModel _$ClubBenefitModelFromJson(Map<String, dynamic> json) =>
    ClubBenefitModel(
      title: json['title'] as String,
      eventsRequired: (json['events_required'] as num).toInt(),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      status: $enumDecode(_$ClubBenefitStatusEnumMap, json['status']),
    );

Map<String, dynamic> _$ClubBenefitModelToJson(ClubBenefitModel instance) =>
    <String, dynamic>{
      'title': instance.title,
      'events_required': instance.eventsRequired,
      'expires_at': instance.expiresAt.toIso8601String(),
      'status': _$ClubBenefitStatusEnumMap[instance.status]!,
    };

const _$ClubBenefitStatusEnumMap = {
  ClubBenefitStatus.locked: 'locked',
  ClubBenefitStatus.unlocked: 'unlocked',
  ClubBenefitStatus.redeemed: 'redeemed',
  ClubBenefitStatus.soldOut: 'soldOut',
};

ClubParticipationModel _$ClubParticipationModelFromJson(
  Map<String, dynamic> json,
) => ClubParticipationModel(
  events:
      (json['events'] as List<dynamic>?)
          ?.map((e) => ClubEventModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  benefit: json['benefit'] == null
      ? null
      : ClubBenefitModel.fromJson(json['benefit'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ClubParticipationModelToJson(
  ClubParticipationModel instance,
) => <String, dynamic>{
  'events': instance.events.map((e) => e.toJson()).toList(),
  'benefit': instance.benefit?.toJson(),
};
