// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StaffPersonModel _$StaffPersonModelFromJson(Map<String, dynamic> json) =>
    StaffPersonModel(
      id: json['id'] as String,
      name: json['name'] as String,
      photoUrl: json['photo_url'] as String?,
    );

Map<String, dynamic> _$StaffPersonModelToJson(StaffPersonModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'photo_url': instance.photoUrl,
    };

StaffScopeModel _$StaffScopeModelFromJson(Map<String, dynamic> json) =>
    StaffScopeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      kind:
          $enumDecodeNullable(
            _$StaffScopeKindEnumMap,
            json['kind'],
            unknownValue: StaffScopeKind.club,
          ) ??
          StaffScopeKind.club,
      logoUrl: json['logo_url'] as String?,
      memberCount: (json['member_count'] as num?)?.toInt() ?? 0,
      adminCount: (json['admin_count'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$StaffScopeModelToJson(StaffScopeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'kind': _$StaffScopeKindEnumMap[instance.kind]!,
      'logo_url': instance.logoUrl,
      'member_count': instance.memberCount,
      'admin_count': instance.adminCount,
    };

const _$StaffScopeKindEnumMap = {
  StaffScopeKind.organization: 'organization',
  StaffScopeKind.club: 'club',
};

StaffAssignmentModel _$StaffAssignmentModelFromJson(
  Map<String, dynamic> json,
) => StaffAssignmentModel(
  scope: StaffScopeModel.fromJson(json['scope'] as Map<String, dynamic>),
  role: $enumDecode(
    _$StaffRoleEnumMap,
    json['role'],
    unknownValue: StaffRole.reception,
  ),
);

Map<String, dynamic> _$StaffAssignmentModelToJson(
  StaffAssignmentModel instance,
) => <String, dynamic>{
  'scope': instance.scope.toJson(),
  'role': _$StaffRoleEnumMap[instance.role]!,
};

const _$StaffRoleEnumMap = {
  StaffRole.admin: 'admin',
  StaffRole.organizer: 'organizer',
  StaffRole.coach: 'coach',
  StaffRole.reception: 'reception',
};

StaffMemberModel _$StaffMemberModelFromJson(Map<String, dynamic> json) =>
    StaffMemberModel(
      person: StaffPersonModel.fromJson(json['person'] as Map<String, dynamic>),
      email: json['email'] as String,
      role: $enumDecode(
        _$StaffRoleEnumMap,
        json['role'],
        unknownValue: StaffRole.reception,
      ),
      since: DateTime.parse(json['since'] as String),
      athletes: (json['athletes'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$StaffMemberModelToJson(StaffMemberModel instance) =>
    <String, dynamic>{
      'person': instance.person.toJson(),
      'email': instance.email,
      'role': _$StaffRoleEnumMap[instance.role]!,
      'since': instance.since.toIso8601String(),
      'athletes': instance.athletes,
    };

StaffMemberPageModel _$StaffMemberPageModelFromJson(
  Map<String, dynamic> json,
) => StaffMemberPageModel(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => StaffMemberModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  nextCursor: json['next_cursor'] as String?,
);

Map<String, dynamic> _$StaffMemberPageModelToJson(
  StaffMemberPageModel instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'next_cursor': instance.nextCursor,
};

StaffInviteModel _$StaffInviteModelFromJson(Map<String, dynamic> json) =>
    StaffInviteModel(
      id: json['id'] as String,
      code: json['code'] as String,
      scope: StaffScopeModel.fromJson(json['scope'] as Map<String, dynamic>),
      email: json['email'] as String,
      role: $enumDecode(
        _$StaffRoleEnumMap,
        json['role'],
        unknownValue: StaffRole.reception,
      ),
      invitedBy: StaffPersonModel.fromJson(
        json['invited_by'] as Map<String, dynamic>,
      ),
      sentAt: DateTime.parse(json['sent_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      status:
          $enumDecodeNullable(
            _$StaffInviteStatusEnumMap,
            json['status'],
            unknownValue: StaffInviteStatus.revoked,
          ) ??
          StaffInviteStatus.pending,
    );

Map<String, dynamic> _$StaffInviteModelToJson(StaffInviteModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'scope': instance.scope.toJson(),
      'email': instance.email,
      'role': _$StaffRoleEnumMap[instance.role]!,
      'invited_by': instance.invitedBy.toJson(),
      'sent_at': instance.sentAt.toIso8601String(),
      'expires_at': instance.expiresAt.toIso8601String(),
      'status': _$StaffInviteStatusEnumMap[instance.status]!,
    };

const _$StaffInviteStatusEnumMap = {
  StaffInviteStatus.pending: 'pending',
  StaffInviteStatus.accepted: 'accepted',
  StaffInviteStatus.declined: 'declined',
  StaffInviteStatus.revoked: 'revoked',
};

StaffInvitePageModel _$StaffInvitePageModelFromJson(
  Map<String, dynamic> json,
) => StaffInvitePageModel(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => StaffInviteModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  nextCursor: json['next_cursor'] as String?,
);

Map<String, dynamic> _$StaffInvitePageModelToJson(
  StaffInvitePageModel instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'next_cursor': instance.nextCursor,
};

StaffAthleteModel _$StaffAthleteModelFromJson(Map<String, dynamic> json) =>
    StaffAthleteModel(
      person: StaffPersonModel.fromJson(json['person'] as Map<String, dynamic>),
      coachId: json['coach_id'] as String?,
      goal: json['goal'] as String? ?? '',
      lastActivityAt: json['last_activity_at'] == null
          ? null
          : DateTime.parse(json['last_activity_at'] as String),
    );

Map<String, dynamic> _$StaffAthleteModelToJson(StaffAthleteModel instance) =>
    <String, dynamic>{
      'person': instance.person.toJson(),
      'coach_id': instance.coachId,
      'goal': instance.goal,
      'last_activity_at': instance.lastActivityAt?.toIso8601String(),
    };
