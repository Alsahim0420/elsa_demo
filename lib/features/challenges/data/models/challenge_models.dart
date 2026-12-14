import 'package:json_annotation/json_annotation.dart';

import '../../../../core/domain/person_ref.dart';
import '../../../clubs/domain/entities/club.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../domain/entities/challenge.dart';
import '../../domain/entities/challenge_activity.dart';
import '../../domain/entities/challenge_query.dart';
import '../../domain/entities/challenge_ranking.dart';

part 'challenge_models.g.dart';

/// Club de un reto o inscrito en él.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ChallengeClubModel {
  const ChallengeClubModel({
    required this.id,
    required this.name,
    this.logoUrl,
  });

  factory ChallengeClubModel.fromJson(Map<String, dynamic> json) =>
      _$ChallengeClubModelFromJson(json);

  factory ChallengeClubModel.fromEntity(ClubRef c) =>
      ChallengeClubModel(id: c.id, name: c.name, logoUrl: c.logoUrl);

  final String id;
  final String name;
  final String? logoUrl;

  Map<String, dynamic> toJson() => _$ChallengeClubModelToJson(this);

  ClubRef toEntity() => ClubRef(id: id, name: name, logoUrl: logoUrl);
}

/// Mi participación y lo que llevo.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ChallengeParticipationModel {
  const ChallengeParticipationModel({
    required this.joinedAt,
    this.value = 0,
    this.score = 0,
    this.reachedAt,
  });

  factory ChallengeParticipationModel.fromJson(Map<String, dynamic> json) =>
      _$ChallengeParticipationModelFromJson(json);

  final DateTime joinedAt;

  /// En la unidad de la meta.
  final double value;

  /// En la unidad del ranking.
  final double score;
  final DateTime? reachedAt;

  Map<String, dynamic> toJson() => _$ChallengeParticipationModelToJson(this);

  ChallengeParticipation toEntity() => ChallengeParticipation(
    joinedAt: joinedAt,
    progress: ChallengeProgress(
      value: value,
      score: score,
      reachedAt: reachedAt,
    ),
  );
}

/// Reto como lo ve la persona.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ChallengeModel {
  const ChallengeModel({
    required this.id,
    required this.metric,
    required this.goal,
    required this.start,
    required this.end,
    this.minKm,
    this.sport = GoalSport.cycling,
    this.description = '',
    this.club,
    this.imageUrl,
    this.participants = 0,
    this.capacity,
    this.closedAt,
    this.indoorCounts = true,
    this.participation,
    this.celebrated = false,
    this.groupGoal,
    this.groupProgress = 0,
  });

  factory ChallengeModel.fromJson(Map<String, dynamic> json) =>
      _$ChallengeModelFromJson(json);

  final String id;
  final ChallengeMetric metric;
  final int goal;

  /// Solo con `outings`.
  final int? minKm;
  final DateTime start;
  final DateTime end;
  final GoalSport sport;
  final String description;
  final ChallengeClubModel? club;
  final String? imageUrl;
  final int participants;
  final int? capacity;
  final DateTime? closedAt;
  final bool indoorCounts;
  final ChallengeParticipationModel? participation;
  final bool celebrated;
  final int? groupGoal;
  final double groupProgress;

  Map<String, dynamic> toJson() => _$ChallengeModelToJson(this);

  Challenge toEntity() => Challenge(
    id: id,
    goal: ChallengeGoal(metric, goal, minKm: minKm),
    start: start,
    end: end,
    sport: sport,
    description: description,
    club: club?.toEntity(),
    imageUrl: imageUrl,
    participants: participants,
    capacity: capacity,
    closedAt: closedAt,
    indoorCounts: indoorCounts,
    participation: participation?.toEntity(),
    celebrated: celebrated,
    groupGoal: groupGoal,
    groupProgress: groupProgress,
  );
}

/// Página de retos.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ChallengePageModel {
  const ChallengePageModel({
    this.items = const [],
    this.nextCursor,
    this.sportCounts = const {},
  });

  factory ChallengePageModel.fromJson(Map<String, dynamic> json) =>
      _$ChallengePageModelFromJson(json);

  final List<ChallengeModel> items;
  final String? nextCursor;
  final Map<GoalSport, int> sportCounts;

  Map<String, dynamic> toJson() => _$ChallengePageModelToJson(this);
}

/// Fila del ranking. Sin `person`, la persona oculta su nombre.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RankingRowModel {
  const RankingRowModel({
    required this.position,
    required this.score,
    this.personId,
    this.personName,
    this.personPhotoUrl,
    this.isMe = false,
  });

  factory RankingRowModel.fromJson(Map<String, dynamic> json) =>
      _$RankingRowModelFromJson(json);

  factory RankingRowModel.fromEntity(RankingRow r) => RankingRowModel(
    position: r.position,
    score: r.score,
    personId: r.person?.id,
    personName: r.person?.name,
    personPhotoUrl: r.person?.photoUrl,
    isMe: r.isMe,
  );

  final int position;
  final double score;
  final String? personId;
  final String? personName;
  final String? personPhotoUrl;
  final bool isMe;

  Map<String, dynamic> toJson() => _$RankingRowModelToJson(this);

  RankingRow toEntity() => RankingRow(
    position: position,
    score: score,
    person: personId == null || personName == null
        ? null
        : PersonRef(id: personId!, name: personName!, photoUrl: personPhotoUrl),
    isMe: isMe,
  );
}

/// Página del ranking y mi puesto.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RankingPageModel {
  const RankingPageModel({this.items = const [], this.nextCursor, this.me});

  factory RankingPageModel.fromJson(Map<String, dynamic> json) =>
      _$RankingPageModelFromJson(json);

  final List<RankingRowModel> items;
  final String? nextCursor;
  final RankingRowModel? me;

  Map<String, dynamic> toJson() => _$RankingPageModelToJson(this);

  ChallengeRankingPage toEntity() => ChallengeRankingPage(
    rows: [for (final r in items) r.toEntity()],
    nextCursor: nextCursor,
    mine: me?.toEntity(),
  );
}

/// Club inscrito y lo que suma.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubStandingModel {
  const ClubStandingModel({
    required this.position,
    required this.club,
    this.score = 0,
  });

  factory ClubStandingModel.fromJson(Map<String, dynamic> json) =>
      _$ClubStandingModelFromJson(json);

  final int position;
  final ChallengeClubModel club;
  final double score;

  Map<String, dynamic> toJson() => _$ClubStandingModelToJson(this);

  ClubStandingRow toEntity() =>
      ClubStandingRow(position: position, club: club.toEntity(), score: score);
}

/// Lista: filtros, orden y cursor (van en la URL).
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ChallengeQueryModel {
  const ChallengeQueryModel({
    this.view,
    this.sports = const [],
    this.metrics = const [],
    this.sort = ChallengeSort.forYou,
    this.cursor,
  });

  factory ChallengeQueryModel.fromJson(Map<String, dynamic> json) =>
      _$ChallengeQueryModelFromJson(json);

  factory ChallengeQueryModel.fromEntity(ChallengeFilter f, {String? cursor}) =>
      ChallengeQueryModel(
        view: f.view,
        sports: [...f.sports],
        metrics: [...f.metrics],
        sort: f.sort,
        cursor: cursor,
      );

  final ChallengeView? view;
  final List<GoalSport> sports;
  final List<ChallengeMetric> metrics;
  final ChallengeSort sort;
  final String? cursor;

  Map<String, dynamic> toJson() => _$ChallengeQueryModelToJson(this);
}

/// Crear o editar un reto de un club.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ChallengeRequestModel {
  const ChallengeRequestModel({
    required this.description,
    required this.start,
    required this.end,
    required this.metric,
    required this.goal,
  });

  factory ChallengeRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ChallengeRequestModelFromJson(json);

  factory ChallengeRequestModel.fromEntity(ChallengeDraft d) =>
      ChallengeRequestModel(
        description: d.description.trim(),
        start: d.start,
        end: d.end,
        metric: d.metric,
        goal: d.amount,
      );

  final String description;
  final DateTime start;
  final DateTime end;
  final ChallengeMetric metric;
  final int goal;

  Map<String, dynamic> toJson() => _$ChallengeRequestModelToJson(this);
}

/// Actividad o sesión hecha que se envía a los retos.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ChallengeActivityModel {
  const ChallengeActivityModel({
    required this.id,
    required this.sport,
    required this.startedAt,
    required this.finishedAt,
    required this.minutes,
    this.distanceKm = 0,
    this.elevationM = 0,
    this.indoor = false,
    this.isManual = false,
  });

  factory ChallengeActivityModel.fromJson(Map<String, dynamic> json) =>
      _$ChallengeActivityModelFromJson(json);

  factory ChallengeActivityModel.fromEntity(ChallengeActivity a) =>
      ChallengeActivityModel(
        id: a.id,
        sport: a.sport,
        startedAt: a.startedAt,
        finishedAt: a.finishedAt,
        minutes: a.minutes,
        distanceKm: a.distanceKm,
        elevationM: a.elevationM,
        indoor: a.indoor,
        isManual: a.isManual,
      );

  final String id;
  final GoalSport sport;
  final DateTime startedAt;
  final DateTime finishedAt;
  final int minutes;
  final double distanceKm;
  final int elevationM;
  final bool indoor;
  final bool isManual;

  Map<String, dynamic> toJson() => _$ChallengeActivityModelToJson(this);

  ChallengeActivity toEntity() => ChallengeActivity(
    id: id,
    sport: sport,
    startedAt: startedAt,
    finishedAt: finishedAt,
    minutes: minutes,
    distanceKm: distanceKm,
    elevationM: elevationM,
    indoor: indoor,
    isManual: isManual,
  );
}

/// Una actividad por enviar, o por quitar si [activity] es `null`.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class PendingActivityModel {
  const PendingActivityModel({required this.id, this.activity});

  factory PendingActivityModel.fromJson(Map<String, dynamic> json) =>
      _$PendingActivityModelFromJson(json);

  final String id;
  final ChallengeActivityModel? activity;

  Map<String, dynamic> toJson() => _$PendingActivityModelToJson(this);
}

/// Lo que falta por enviar (se guarda en el equipo).
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ChallengeOutboxModel {
  const ChallengeOutboxModel({
    this.activities = const [],
    this.celebrated = const [],
  });

  factory ChallengeOutboxModel.fromJson(Map<String, dynamic> json) =>
      _$ChallengeOutboxModelFromJson(json);

  /// En el orden en que pasaron.
  final List<PendingActivityModel> activities;

  /// Retos cuya celebración ya se vio.
  final List<String> celebrated;

  bool get isEmpty => activities.isEmpty && celebrated.isEmpty;

  Map<String, dynamic> toJson() => _$ChallengeOutboxModelToJson(this);
}
