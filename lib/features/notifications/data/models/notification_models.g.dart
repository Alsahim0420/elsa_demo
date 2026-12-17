// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationActorModel _$NotificationActorModelFromJson(
  Map<String, dynamic> json,
) => NotificationActorModel(
  id: json['id'] as String,
  name: json['name'] as String,
  photoUrl: json['photo_url'] as String?,
);

Map<String, dynamic> _$NotificationActorModelToJson(
  NotificationActorModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'photo_url': instance.photoUrl,
};

NotificationTargetModel _$NotificationTargetModelFromJson(
  Map<String, dynamic> json,
) => NotificationTargetModel(
  kind: $enumDecodeNullable(
    _$NotificationTargetKindEnumMap,
    json['kind'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  id: json['id'] as String,
  name: json['name'] as String? ?? '',
  available: json['available'] as bool? ?? true,
);

Map<String, dynamic> _$NotificationTargetModelToJson(
  NotificationTargetModel instance,
) => <String, dynamic>{
  'kind': _$NotificationTargetKindEnumMap[instance.kind],
  'id': instance.id,
  'name': instance.name,
  'available': instance.available,
};

const _$NotificationTargetKindEnumMap = {
  NotificationTargetKind.post: 'post',
  NotificationTargetKind.athlete: 'athlete',
  NotificationTargetKind.club: 'club',
  NotificationTargetKind.clubChat: 'clubChat',
  NotificationTargetKind.event: 'event',
  NotificationTargetKind.challenge: 'challenge',
  NotificationTargetKind.session: 'session',
  NotificationTargetKind.coach: 'coach',
  NotificationTargetKind.plan: 'plan',
  NotificationTargetKind.clubPoints: 'clubPoints',
  NotificationTargetKind.clubBenefits: 'clubBenefits',
  NotificationTargetKind.order: 'order',
};

NotificationActionModel _$NotificationActionModelFromJson(
  Map<String, dynamic> json,
) => NotificationActionModel(
  kind: $enumDecode(_$NotificationActionKindEnumMap, json['kind']),
  state:
      $enumDecodeNullable(_$NotificationActionStateEnumMap, json['state']) ??
      NotificationActionState.pending,
  requestId: json['request_id'] as String?,
);

Map<String, dynamic> _$NotificationActionModelToJson(
  NotificationActionModel instance,
) => <String, dynamic>{
  'kind': _$NotificationActionKindEnumMap[instance.kind]!,
  'state': _$NotificationActionStateEnumMap[instance.state]!,
  'request_id': instance.requestId,
};

const _$NotificationActionKindEnumMap = {
  NotificationActionKind.clubRequest: 'clubRequest',
  NotificationActionKind.eventInvite: 'eventInvite',
};

const _$NotificationActionStateEnumMap = {
  NotificationActionState.pending: 'pending',
  NotificationActionState.accepted: 'accepted',
  NotificationActionState.declined: 'declined',
};

NotificationModel _$NotificationModelFromJson(Map<String, dynamic> json) =>
    NotificationModel(
      id: json['id'] as String,
      type: $enumDecodeNullable(
        _$NotificationTypeEnumMap,
        json['type'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      target: NotificationTargetModel.fromJson(
        json['target'] as Map<String, dynamic>,
      ),
      read: json['read'] as bool? ?? false,
      actor: json['actor'] == null
          ? null
          : NotificationActorModel.fromJson(
              json['actor'] as Map<String, dynamic>,
            ),
      othersCount: (json['others_count'] as num?)?.toInt() ?? 0,
      clubName: json['club_name'] as String?,
      eventAt: json['event_at'] == null
          ? null
          : DateTime.parse(json['event_at'] as String),
      admin: json['admin'] as bool? ?? false,
      preview: json['preview'] as String?,
      action: json['action'] == null
          ? null
          : NotificationActionModel.fromJson(
              json['action'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$NotificationModelToJson(NotificationModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$NotificationTypeEnumMap[instance.type],
      'created_at': instance.createdAt.toIso8601String(),
      'target': instance.target.toJson(),
      'read': instance.read,
      'actor': instance.actor?.toJson(),
      'others_count': instance.othersCount,
      'club_name': instance.clubName,
      'event_at': instance.eventAt?.toIso8601String(),
      'admin': instance.admin,
      'preview': instance.preview,
      'action': instance.action?.toJson(),
    };

const _$NotificationTypeEnumMap = {
  NotificationType.postLiked: 'postLiked',
  NotificationType.postCommented: 'postCommented',
  NotificationType.newFollower: 'newFollower',
  NotificationType.clubJoinRequest: 'clubJoinRequest',
  NotificationType.clubRequestAccepted: 'clubRequestAccepted',
  NotificationType.clubRoleChanged: 'clubRoleChanged',
  NotificationType.clubMessage: 'clubMessage',
  NotificationType.clubEventCreated: 'clubEventCreated',
  NotificationType.eventInvite: 'eventInvite',
  NotificationType.eventRegistered: 'eventRegistered',
  NotificationType.eventWaitlistPromoted: 'eventWaitlistPromoted',
  NotificationType.eventCancelled: 'eventCancelled',
  NotificationType.eventReminder: 'eventReminder',
  NotificationType.challengeStarted: 'challengeStarted',
  NotificationType.challengeEndingSoon: 'challengeEndingSoon',
  NotificationType.challengeGoalReached: 'challengeGoalReached',
  NotificationType.clubChallengeCreated: 'clubChallengeCreated',
  NotificationType.sessionToday: 'sessionToday',
  NotificationType.coachMessage: 'coachMessage',
  NotificationType.proTrialEnding: 'proTrialEnding',
  NotificationType.proPaymentConfirmed: 'proPaymentConfirmed',
  NotificationType.proRenewalFailed: 'proRenewalFailed',
  NotificationType.clubPointsExpiring: 'clubPointsExpiring',
  NotificationType.clubLevelUp: 'clubLevelUp',
  NotificationType.clubOrderShipped: 'clubOrderShipped',
  NotificationType.clubReturnApproved: 'clubReturnApproved',
};

NotificationPageModel _$NotificationPageModelFromJson(
  Map<String, dynamic> json,
) => NotificationPageModel(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  nextCursor: json['next_cursor'] as String?,
  unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$NotificationPageModelToJson(
  NotificationPageModel instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'next_cursor': instance.nextCursor,
  'unread_count': instance.unreadCount,
};

ReminderModel _$ReminderModelFromJson(Map<String, dynamic> json) =>
    ReminderModel(
      at: DateTime.parse(json['at'] as String),
      notification: NotificationModel.fromJson(
        json['notification'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$ReminderModelToJson(ReminderModel instance) =>
    <String, dynamic>{
      'at': instance.at.toIso8601String(),
      'notification': instance.notification.toJson(),
    };

DeviceRegistrationModel _$DeviceRegistrationModelFromJson(
  Map<String, dynamic> json,
) => DeviceRegistrationModel(
  token: json['token'] as String,
  platform: json['platform'] as String,
  timeZone: json['time_zone'] as String,
  locale: json['locale'] as String? ?? 'es-CO',
);

Map<String, dynamic> _$DeviceRegistrationModelToJson(
  DeviceRegistrationModel instance,
) => <String, dynamic>{
  'token': instance.token,
  'platform': instance.platform,
  'time_zone': instance.timeZone,
  'locale': instance.locale,
};
