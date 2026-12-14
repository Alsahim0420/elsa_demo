// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'challenge_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChallengeClubModel _$ChallengeClubModelFromJson(Map<String, dynamic> json) =>
    ChallengeClubModel(
      id: json['id'] as String,
      name: json['name'] as String,
      logoUrl: json['logo_url'] as String?,
    );

Map<String, dynamic> _$ChallengeClubModelToJson(ChallengeClubModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'logo_url': instance.logoUrl,
    };

ChallengeParticipationModel _$ChallengeParticipationModelFromJson(
  Map<String, dynamic> json,
) => ChallengeParticipationModel(
  joinedAt: DateTime.parse(json['joined_at'] as String),
  value: (json['value'] as num?)?.toDouble() ?? 0,
  score: (json['score'] as num?)?.toDouble() ?? 0,
  reachedAt: json['reached_at'] == null
      ? null
      : DateTime.parse(json['reached_at'] as String),
);

Map<String, dynamic> _$ChallengeParticipationModelToJson(
  ChallengeParticipationModel instance,
) => <String, dynamic>{
  'joined_at': instance.joinedAt.toIso8601String(),
  'value': instance.value,
  'score': instance.score,
  'reached_at': instance.reachedAt?.toIso8601String(),
};

ChallengeModel _$ChallengeModelFromJson(Map<String, dynamic> json) =>
    ChallengeModel(
      id: json['id'] as String,
      metric: $enumDecode(_$ChallengeMetricEnumMap, json['metric']),
      goal: (json['goal'] as num).toInt(),
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
      minKm: (json['min_km'] as num?)?.toInt(),
      sport:
          $enumDecodeNullable(_$GoalSportEnumMap, json['sport']) ??
          GoalSport.cycling,
      description: json['description'] as String? ?? '',
      club: json['club'] == null
          ? null
          : ChallengeClubModel.fromJson(json['club'] as Map<String, dynamic>),
      imageUrl: json['image_url'] as String?,
      participants: (json['participants'] as num?)?.toInt() ?? 0,
      capacity: (json['capacity'] as num?)?.toInt(),
      closedAt: json['closed_at'] == null
          ? null
          : DateTime.parse(json['closed_at'] as String),
      indoorCounts: json['indoor_counts'] as bool? ?? true,
      participation: json['participation'] == null
          ? null
          : ChallengeParticipationModel.fromJson(
              json['participation'] as Map<String, dynamic>,
            ),
      celebrated: json['celebrated'] as bool? ?? false,
      groupGoal: (json['group_goal'] as num?)?.toInt(),
      groupProgress: (json['group_progress'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$ChallengeModelToJson(ChallengeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'metric': _$ChallengeMetricEnumMap[instance.metric]!,
      'goal': instance.goal,
      'min_km': instance.minKm,
      'start': instance.start.toIso8601String(),
      'end': instance.end.toIso8601String(),
      'sport': _$GoalSportEnumMap[instance.sport]!,
      'description': instance.description,
      'club': instance.club?.toJson(),
      'image_url': instance.imageUrl,
      'participants': instance.participants,
      'capacity': instance.capacity,
      'closed_at': instance.closedAt?.toIso8601String(),
      'indoor_counts': instance.indoorCounts,
      'participation': instance.participation?.toJson(),
      'celebrated': instance.celebrated,
      'group_goal': instance.groupGoal,
      'group_progress': instance.groupProgress,
    };

const _$ChallengeMetricEnumMap = {
  ChallengeMetric.time: 'time',
  ChallengeMetric.distance: 'distance',
  ChallengeMetric.elevation: 'elevation',
  ChallengeMetric.outings: 'outings',
};

const _$GoalSportEnumMap = {
  GoalSport.cycling: 'cycling',
  GoalSport.running: 'running',
};

ChallengePageModel _$ChallengePageModelFromJson(Map<String, dynamic> json) =>
    ChallengePageModel(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => ChallengeModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      nextCursor: json['next_cursor'] as String?,
      sportCounts:
          (json['sport_counts'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              $enumDecode(_$GoalSportEnumMap, k),
              (e as num).toInt(),
            ),
          ) ??
          const {},
    );

Map<String, dynamic> _$ChallengePageModelToJson(ChallengePageModel instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'next_cursor': instance.nextCursor,
      'sport_counts': instance.sportCounts.map(
        (k, e) => MapEntry(_$GoalSportEnumMap[k]!, e),
      ),
    };

RankingRowModel _$RankingRowModelFromJson(Map<String, dynamic> json) =>
    RankingRowModel(
      position: (json['position'] as num).toInt(),
      score: (json['score'] as num).toDouble(),
      personId: json['person_id'] as String?,
      personName: json['person_name'] as String?,
      personPhotoUrl: json['person_photo_url'] as String?,
      isMe: json['is_me'] as bool? ?? false,
    );

Map<String, dynamic> _$RankingRowModelToJson(RankingRowModel instance) =>
    <String, dynamic>{
      'position': instance.position,
      'score': instance.score,
      'person_id': instance.personId,
      'person_name': instance.personName,
      'person_photo_url': instance.personPhotoUrl,
      'is_me': instance.isMe,
    };

RankingPageModel _$RankingPageModelFromJson(Map<String, dynamic> json) =>
    RankingPageModel(
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => RankingRowModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      nextCursor: json['next_cursor'] as String?,
      me: json['me'] == null
          ? null
          : RankingRowModel.fromJson(json['me'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RankingPageModelToJson(RankingPageModel instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'next_cursor': instance.nextCursor,
      'me': instance.me?.toJson(),
    };

ClubStandingModel _$ClubStandingModelFromJson(Map<String, dynamic> json) =>
    ClubStandingModel(
      position: (json['position'] as num).toInt(),
      club: ChallengeClubModel.fromJson(json['club'] as Map<String, dynamic>),
      score: (json['score'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$ClubStandingModelToJson(ClubStandingModel instance) =>
    <String, dynamic>{
      'position': instance.position,
      'club': instance.club.toJson(),
      'score': instance.score,
    };

ChallengeQueryModel _$ChallengeQueryModelFromJson(Map<String, dynamic> json) =>
    ChallengeQueryModel(
      view: $enumDecodeNullable(_$ChallengeViewEnumMap, json['view']),
      sports:
          (json['sports'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$GoalSportEnumMap, e))
              .toList() ??
          const [],
      metrics:
          (json['metrics'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$ChallengeMetricEnumMap, e))
              .toList() ??
          const [],
      sort:
          $enumDecodeNullable(_$ChallengeSortEnumMap, json['sort']) ??
          ChallengeSort.forYou,
      cursor: json['cursor'] as String?,
    );

Map<String, dynamic> _$ChallengeQueryModelToJson(
  ChallengeQueryModel instance,
) => <String, dynamic>{
  'view': _$ChallengeViewEnumMap[instance.view],
  'sports': instance.sports.map((e) => _$GoalSportEnumMap[e]!).toList(),
  'metrics': instance.metrics.map((e) => _$ChallengeMetricEnumMap[e]!).toList(),
  'sort': _$ChallengeSortEnumMap[instance.sort]!,
  'cursor': instance.cursor,
};

const _$ChallengeViewEnumMap = {
  ChallengeView.mine: 'mine',
  ChallengeView.available: 'available',
  ChallengeView.finished: 'finished',
};

const _$ChallengeSortEnumMap = {
  ChallengeSort.forYou: 'forYou',
  ChallengeSort.endingSoon: 'endingSoon',
  ChallengeSort.mostPopular: 'mostPopular',
};

ChallengeRequestModel _$ChallengeRequestModelFromJson(
  Map<String, dynamic> json,
) => ChallengeRequestModel(
  description: json['description'] as String,
  start: DateTime.parse(json['start'] as String),
  end: DateTime.parse(json['end'] as String),
  metric: $enumDecode(_$ChallengeMetricEnumMap, json['metric']),
  goal: (json['goal'] as num).toInt(),
);

Map<String, dynamic> _$ChallengeRequestModelToJson(
  ChallengeRequestModel instance,
) => <String, dynamic>{
  'description': instance.description,
  'start': instance.start.toIso8601String(),
  'end': instance.end.toIso8601String(),
  'metric': _$ChallengeMetricEnumMap[instance.metric]!,
  'goal': instance.goal,
};

ChallengeActivityModel _$ChallengeActivityModelFromJson(
  Map<String, dynamic> json,
) => ChallengeActivityModel(
  id: json['id'] as String,
  sport: $enumDecode(_$GoalSportEnumMap, json['sport']),
  startedAt: DateTime.parse(json['started_at'] as String),
  finishedAt: DateTime.parse(json['finished_at'] as String),
  minutes: (json['minutes'] as num).toInt(),
  distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0,
  elevationM: (json['elevation_m'] as num?)?.toInt() ?? 0,
  indoor: json['indoor'] as bool? ?? false,
  isManual: json['is_manual'] as bool? ?? false,
);

Map<String, dynamic> _$ChallengeActivityModelToJson(
  ChallengeActivityModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'sport': _$GoalSportEnumMap[instance.sport]!,
  'started_at': instance.startedAt.toIso8601String(),
  'finished_at': instance.finishedAt.toIso8601String(),
  'minutes': instance.minutes,
  'distance_km': instance.distanceKm,
  'elevation_m': instance.elevationM,
  'indoor': instance.indoor,
  'is_manual': instance.isManual,
};

PendingActivityModel _$PendingActivityModelFromJson(
  Map<String, dynamic> json,
) => PendingActivityModel(
  id: json['id'] as String,
  activity: json['activity'] == null
      ? null
      : ChallengeActivityModel.fromJson(
          json['activity'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$PendingActivityModelToJson(
  PendingActivityModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'activity': instance.activity?.toJson(),
};

ChallengeOutboxModel _$ChallengeOutboxModelFromJson(
  Map<String, dynamic> json,
) => ChallengeOutboxModel(
  activities:
      (json['activities'] as List<dynamic>?)
          ?.map((e) => PendingActivityModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  celebrated:
      (json['celebrated'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
);

Map<String, dynamic> _$ChallengeOutboxModelToJson(
  ChallengeOutboxModel instance,
) => <String, dynamic>{
  'activities': instance.activities.map((e) => e.toJson()).toList(),
  'celebrated': instance.celebrated,
};
