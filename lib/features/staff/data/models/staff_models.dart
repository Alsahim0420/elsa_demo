import 'package:json_annotation/json_annotation.dart';

import '../../../../core/domain/person_ref.dart';
import '../../domain/entities/staff.dart';

part 'staff_models.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class StaffPersonModel {
  const StaffPersonModel({required this.id, required this.name, this.photoUrl});

  factory StaffPersonModel.fromJson(Map<String, dynamic> json) =>
      _$StaffPersonModelFromJson(json);

  factory StaffPersonModel.fromEntity(PersonRef p) =>
      StaffPersonModel(id: p.id, name: p.name, photoUrl: p.photoUrl);

  final String id;
  final String name;
  final String? photoUrl;

  Map<String, dynamic> toJson() => _$StaffPersonModelToJson(this);

  PersonRef toEntity() => PersonRef(id: id, name: name, photoUrl: photoUrl);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class StaffScopeModel {
  const StaffScopeModel({
    required this.id,
    required this.name,
    this.kind = StaffScopeKind.club,
    this.logoUrl,
    this.memberCount = 0,
    this.adminCount = 1,
  });

  factory StaffScopeModel.fromJson(Map<String, dynamic> json) =>
      _$StaffScopeModelFromJson(json);

  final String id;
  final String name;
  @JsonKey(unknownEnumValue: StaffScopeKind.club)
  final StaffScopeKind kind;
  final String? logoUrl;
  final int memberCount;
  final int adminCount;

  Map<String, dynamic> toJson() => _$StaffScopeModelToJson(this);

  StaffScope toEntity() => StaffScope(
    id: id,
    name: name,
    kind: kind,
    logoUrl: logoUrl,
    memberCount: memberCount,
    adminCount: adminCount,
  );
}

/// Mi rol en un ámbito. Un rol que la app no conoce se lee como recepción
/// (el que menos puede).
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class StaffAssignmentModel {
  const StaffAssignmentModel({required this.scope, required this.role});

  factory StaffAssignmentModel.fromJson(Map<String, dynamic> json) =>
      _$StaffAssignmentModelFromJson(json);

  final StaffScopeModel scope;
  @JsonKey(unknownEnumValue: StaffRole.reception)
  final StaffRole role;

  Map<String, dynamic> toJson() => _$StaffAssignmentModelToJson(this);

  StaffAssignment toEntity() =>
      StaffAssignment(scope: scope.toEntity(), role: role);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class StaffMemberModel {
  const StaffMemberModel({
    required this.person,
    required this.email,
    required this.role,
    required this.since,
    this.athletes = 0,
  });

  factory StaffMemberModel.fromJson(Map<String, dynamic> json) =>
      _$StaffMemberModelFromJson(json);

  factory StaffMemberModel.fromEntity(StaffMember m) => StaffMemberModel(
    person: StaffPersonModel.fromEntity(m.person),
    email: m.email,
    role: m.role,
    since: m.since,
    athletes: m.athletes,
  );

  final StaffPersonModel person;
  final String email;
  @JsonKey(unknownEnumValue: StaffRole.reception)
  final StaffRole role;
  final DateTime since;
  final int athletes;

  Map<String, dynamic> toJson() => _$StaffMemberModelToJson(this);

  StaffMember toEntity() => StaffMember(
    person: person.toEntity(),
    email: email,
    role: role,
    since: since,
    athletes: athletes,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class StaffMemberPageModel {
  const StaffMemberPageModel({this.items = const [], this.nextCursor});

  factory StaffMemberPageModel.fromJson(Map<String, dynamic> json) =>
      _$StaffMemberPageModelFromJson(json);

  final List<StaffMemberModel> items;
  final String? nextCursor;

  Map<String, dynamic> toJson() => _$StaffMemberPageModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class StaffInviteModel {
  const StaffInviteModel({
    required this.id,
    required this.code,
    required this.scope,
    required this.email,
    required this.role,
    required this.invitedBy,
    required this.sentAt,
    required this.expiresAt,
    this.status = StaffInviteStatus.pending,
  });

  factory StaffInviteModel.fromJson(Map<String, dynamic> json) =>
      _$StaffInviteModelFromJson(json);

  final String id;
  final String code;
  final StaffScopeModel scope;
  final String email;
  @JsonKey(unknownEnumValue: StaffRole.reception)
  final StaffRole role;
  final StaffPersonModel invitedBy;
  final DateTime sentAt;
  final DateTime expiresAt;
  @JsonKey(unknownEnumValue: StaffInviteStatus.revoked)
  final StaffInviteStatus status;

  Map<String, dynamic> toJson() => _$StaffInviteModelToJson(this);

  StaffInvite toEntity() => StaffInvite(
    id: id,
    code: code,
    scope: scope.toEntity(),
    email: email,
    role: role,
    invitedBy: invitedBy.toEntity(),
    sentAt: sentAt,
    expiresAt: expiresAt,
    status: status,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class StaffInvitePageModel {
  const StaffInvitePageModel({this.items = const [], this.nextCursor});

  factory StaffInvitePageModel.fromJson(Map<String, dynamic> json) =>
      _$StaffInvitePageModelFromJson(json);

  final List<StaffInviteModel> items;
  final String? nextCursor;

  Map<String, dynamic> toJson() => _$StaffInvitePageModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class StaffAthleteModel {
  const StaffAthleteModel({
    required this.person,
    this.coachId,
    this.goal = '',
    this.lastActivityAt,
  });

  factory StaffAthleteModel.fromJson(Map<String, dynamic> json) =>
      _$StaffAthleteModelFromJson(json);

  final StaffPersonModel person;
  final String? coachId;
  final String goal;
  final DateTime? lastActivityAt;

  Map<String, dynamic> toJson() => _$StaffAthleteModelToJson(this);

  StaffAthlete toEntity() => StaffAthlete(
    person: person.toEntity(),
    coachId: coachId,
    goal: goal,
    lastActivityAt: lastActivityAt,
  );
}
