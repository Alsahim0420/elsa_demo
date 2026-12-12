import 'package:json_annotation/json_annotation.dart';

import '../../../../core/domain/person_ref.dart';
import '../../domain/entities/club.dart';
import '../../domain/entities/club_content.dart';
import '../../domain/entities/club_member.dart';

part 'club_models.g.dart';

/// Persona: miembro, asistente o autor.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubPersonModel {
  const ClubPersonModel({required this.id, required this.name, this.photoUrl});

  factory ClubPersonModel.fromJson(Map<String, dynamic> json) =>
      _$ClubPersonModelFromJson(json);

  factory ClubPersonModel.fromEntity(PersonRef p) =>
      ClubPersonModel(id: p.id, name: p.name, photoUrl: p.photoUrl);

  final String id;
  final String name;
  final String? photoUrl;

  Map<String, dynamic> toJson() => _$ClubPersonModelToJson(this);

  PersonRef toEntity() => PersonRef(id: id, name: name, photoUrl: photoUrl);
}

/// Club como lo ve la persona.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubModel {
  const ClubModel({
    required this.id,
    required this.name,
    this.sport = ClubSport.cycling,
    this.visibility = ClubVisibility.public,
    this.description = '',
    this.city = '',
    this.logoUrl,
    this.memberCount = 0,
    this.adminCount = 1,
    this.standing = ClubStanding.none,
    this.role = ClubRole.member,
    this.pendingRequests = 0,
    this.attendedEvents = 0,
    this.benefitsAvailable = 0,
  });

  factory ClubModel.fromJson(Map<String, dynamic> json) =>
      _$ClubModelFromJson(json);

  final String id;
  final String name;
  final ClubSport sport;
  final ClubVisibility visibility;
  final String description;
  final String city;
  final String? logoUrl;
  final int memberCount;
  final int adminCount;
  final ClubStanding standing;
  final ClubRole role;
  final int pendingRequests;
  final int attendedEvents;
  final int benefitsAvailable;

  Map<String, dynamic> toJson() => _$ClubModelToJson(this);

  Club toEntity() => Club(
    id: id,
    name: name,
    sport: sport,
    visibility: visibility,
    description: description,
    city: city,
    logoUrl: logoUrl,
    memberCount: memberCount,
    adminCount: adminCount,
    standing: standing,
    role: role,
    pendingRequests: pendingRequests,
    attendedEvents: attendedEvents,
    benefitsAvailable: benefitsAvailable,
  );
}

/// Página de clubes.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubPageModel {
  const ClubPageModel({this.items = const [], this.nextCursor});

  factory ClubPageModel.fromJson(Map<String, dynamic> json) =>
      _$ClubPageModelFromJson(json);

  final List<ClubModel> items;
  final String? nextCursor;

  Map<String, dynamic> toJson() => _$ClubPageModelToJson(this);
}

/// Crear o editar un club.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubRequestModel {
  const ClubRequestModel({
    required this.name,
    required this.description,
    required this.city,
    required this.sport,
    required this.visibility,
    this.logoUrl,
  });

  factory ClubRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ClubRequestModelFromJson(json);

  factory ClubRequestModel.fromEntity(ClubDraft d) => ClubRequestModel(
    name: d.name,
    description: d.description,
    city: d.city,
    sport: d.sport,
    visibility: d.visibility,
    logoUrl: d.logoUrl,
  );

  final String name;
  final String description;
  final String city;
  final ClubSport sport;
  final ClubVisibility visibility;
  final String? logoUrl;

  Map<String, dynamic> toJson() => _$ClubRequestModelToJson(this);
}

/// Miembro y su rol.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubMemberModel {
  const ClubMemberModel({required this.person, this.role = ClubRole.member});

  factory ClubMemberModel.fromJson(Map<String, dynamic> json) =>
      _$ClubMemberModelFromJson(json);

  final ClubPersonModel person;
  final ClubRole role;

  Map<String, dynamic> toJson() => _$ClubMemberModelToJson(this);

  ClubMember toEntity() => ClubMember(person: person.toEntity(), role: role);
}

/// Página de miembros.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubMemberPageModel {
  const ClubMemberPageModel({this.items = const [], this.nextCursor});

  factory ClubMemberPageModel.fromJson(Map<String, dynamic> json) =>
      _$ClubMemberPageModelFromJson(json);

  final List<ClubMemberModel> items;
  final String? nextCursor;

  Map<String, dynamic> toJson() => _$ClubMemberPageModelToJson(this);
}

/// Solicitud de entrada.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class JoinRequestModel {
  const JoinRequestModel({required this.id, required this.person});

  factory JoinRequestModel.fromJson(Map<String, dynamic> json) =>
      _$JoinRequestModelFromJson(json);

  final String id;
  final ClubPersonModel person;

  Map<String, dynamic> toJson() => _$JoinRequestModelToJson(this);

  JoinRequest toEntity() => JoinRequest(id: id, person: person.toEntity());
}

/// Evento del club.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubEventModel {
  const ClubEventModel({
    required this.id,
    required this.clubId,
    required this.name,
    required this.startsAt,
    required this.place,
    this.description = '',
    this.attendees = const [],
    this.attendeeCount = 0,
    this.attendance = ClubAttendance.none,
  });

  factory ClubEventModel.fromJson(Map<String, dynamic> json) =>
      _$ClubEventModelFromJson(json);

  final String id;
  final String clubId;
  final String name;
  final DateTime startsAt;
  final String place;
  final String description;
  final List<ClubPersonModel> attendees;
  final int attendeeCount;
  final ClubAttendance attendance;

  Map<String, dynamic> toJson() => _$ClubEventModelToJson(this);

  ClubEvent toEntity() => ClubEvent(
    id: id,
    clubId: clubId,
    name: name,
    startsAt: startsAt,
    place: place,
    description: description,
    attendees: [for (final x in attendees) x.toEntity()],
    attendeeCount: attendeeCount,
    attendance: attendance,
  );
}

/// Crear un evento.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubEventRequestModel {
  const ClubEventRequestModel({
    required this.name,
    required this.startsAt,
    required this.place,
    required this.description,
  });

  factory ClubEventRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ClubEventRequestModelFromJson(json);

  factory ClubEventRequestModel.fromEntity(ClubEventDraft d) =>
      ClubEventRequestModel(
        name: d.name,
        startsAt: d.startsAt,
        place: d.place,
        description: d.description,
      );

  final String name;
  final DateTime startsAt;
  final String place;
  final String description;

  Map<String, dynamic> toJson() => _$ClubEventRequestModelToJson(this);
}

/// Reto del club.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubChallengeModel {
  const ClubChallengeModel({
    required this.id,
    required this.clubId,
    required this.metric,
    required this.groupGoal,
    this.personalGoal,
    required this.start,
    required this.end,
    this.description = '',
    this.myProgress = 0,
    this.groupProgress = 0,
    this.joined = false,
    this.sport = ClubSport.cycling,
  });

  factory ClubChallengeModel.fromJson(Map<String, dynamic> json) =>
      _$ClubChallengeModelFromJson(json);

  final String id;
  final String clubId;
  final ClubChallengeMetric metric;
  final int groupGoal;
  final int? personalGoal;
  final DateTime start;
  final DateTime end;
  final String description;
  final int myProgress;
  final int groupProgress;
  final bool joined;
  final ClubSport sport;

  Map<String, dynamic> toJson() => _$ClubChallengeModelToJson(this);

  ClubChallenge toEntity() => ClubChallenge(
    id: id,
    clubId: clubId,
    metric: metric,
    groupGoal: groupGoal,
    personalGoal: personalGoal,
    start: start,
    end: end,
    description: description,
    myProgress: myProgress,
    groupProgress: groupProgress,
    joined: joined,
    running: sport == ClubSport.running,
  );
}

/// Crear un reto.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubChallengeRequestModel {
  const ClubChallengeRequestModel({
    required this.description,
    required this.start,
    required this.end,
    required this.metric,
    required this.goal,
  });

  factory ClubChallengeRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ClubChallengeRequestModelFromJson(json);

  factory ClubChallengeRequestModel.fromEntity(ClubChallengeDraft d) =>
      ClubChallengeRequestModel(
        description: d.description,
        start: d.start,
        end: d.end,
        metric: d.metric,
        goal: d.goal,
      );

  final String description;
  final DateTime start;
  final DateTime end;
  final ClubChallengeMetric metric;
  final int goal;

  Map<String, dynamic> toJson() => _$ClubChallengeRequestModelToJson(this);
}

/// Destacado.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubHighlightModel {
  const ClubHighlightModel({
    required this.id,
    required this.clubId,
    required this.kind,
    required this.text,
    required this.createdAt,
    this.photoUrl,
    this.pinned = false,
  });

  factory ClubHighlightModel.fromJson(Map<String, dynamic> json) =>
      _$ClubHighlightModelFromJson(json);

  final String id;
  final String clubId;
  final ClubHighlightKind kind;
  final String text;
  final DateTime createdAt;
  final String? photoUrl;
  final bool pinned;

  Map<String, dynamic> toJson() => _$ClubHighlightModelToJson(this);

  ClubHighlight toEntity() => ClubHighlight(
    id: id,
    clubId: clubId,
    kind: kind,
    text: text,
    createdAt: createdAt,
    photoUrl: photoUrl,
    pinned: pinned,
  );
}

/// Página de destacados.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubHighlightPageModel {
  const ClubHighlightPageModel({this.items = const [], this.nextCursor});

  factory ClubHighlightPageModel.fromJson(Map<String, dynamic> json) =>
      _$ClubHighlightPageModelFromJson(json);

  final List<ClubHighlightModel> items;
  final String? nextCursor;

  Map<String, dynamic> toJson() => _$ClubHighlightPageModelToJson(this);
}

/// Publicar un destacado.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubHighlightRequestModel {
  const ClubHighlightRequestModel({
    required this.kind,
    required this.text,
    this.pinned = false,
    this.mediaUrl,
  });

  factory ClubHighlightRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ClubHighlightRequestModelFromJson(json);

  factory ClubHighlightRequestModel.fromEntity(ClubHighlightDraft d) =>
      ClubHighlightRequestModel(
        kind: d.kind,
        text: d.text,
        pinned: d.pinned,
        mediaUrl: d.mediaUrl,
      );

  final ClubHighlightKind kind;
  final String text;
  final bool pinned;
  final String? mediaUrl;

  Map<String, dynamic> toJson() => _$ClubHighlightRequestModelToJson(this);
}

/// Mensaje del chat.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubMessageModel {
  const ClubMessageModel({
    required this.id,
    required this.author,
    required this.text,
    required this.sentAt,
  });

  factory ClubMessageModel.fromJson(Map<String, dynamic> json) =>
      _$ClubMessageModelFromJson(json);

  final String id;
  final ClubPersonModel author;
  final String text;
  final DateTime sentAt;

  Map<String, dynamic> toJson() => _$ClubMessageModelToJson(this);

  ClubMessage toEntity() => ClubMessage(
    id: id,
    author: author.toEntity(),
    text: text,
    sentAt: sentAt,
  );
}

/// Beneficio por participar.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubBenefitModel {
  const ClubBenefitModel({
    required this.title,
    required this.eventsRequired,
    required this.expiresAt,
    required this.status,
  });

  factory ClubBenefitModel.fromJson(Map<String, dynamic> json) =>
      _$ClubBenefitModelFromJson(json);

  final String title;
  final int eventsRequired;
  final DateTime expiresAt;
  final ClubBenefitStatus status;

  Map<String, dynamic> toJson() => _$ClubBenefitModelToJson(this);

  ClubBenefit toEntity() => ClubBenefit(
    title: title,
    eventsRequired: eventsRequired,
    expiresAt: expiresAt,
    status: status,
  );
}

/// Mis eventos con el club y su beneficio.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubParticipationModel {
  const ClubParticipationModel({this.events = const [], this.benefit});

  factory ClubParticipationModel.fromJson(Map<String, dynamic> json) =>
      _$ClubParticipationModelFromJson(json);

  final List<ClubEventModel> events;
  final ClubBenefitModel? benefit;

  Map<String, dynamic> toJson() => _$ClubParticipationModelToJson(this);

  ClubParticipation toEntity() => ClubParticipation(
    events: [for (final x in events) x.toEntity()],
    benefit: benefit?.toEntity(),
  );
}
