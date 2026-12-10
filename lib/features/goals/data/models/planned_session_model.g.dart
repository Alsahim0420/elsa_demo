// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'planned_session_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionBlockModel _$SessionBlockModelFromJson(Map<String, dynamic> json) =>
    SessionBlockModel(
      kind: $enumDecode(_$SessionBlockKindEnumMap, json['kind']),
      minutes: (json['minutes'] as num).toInt(),
      zone: (json['zone'] as num).toInt(),
    );

Map<String, dynamic> _$SessionBlockModelToJson(SessionBlockModel instance) =>
    <String, dynamic>{
      'kind': _$SessionBlockKindEnumMap[instance.kind]!,
      'minutes': instance.minutes,
      'zone': instance.zone,
    };

const _$SessionBlockKindEnumMap = {
  SessionBlockKind.warmUp: 'warmUp',
  SessionBlockKind.main: 'main',
  SessionBlockKind.coolDown: 'coolDown',
};

PlannedSessionModel _$PlannedSessionModelFromJson(Map<String, dynamic> json) =>
    PlannedSessionModel(
      id: json['id'] as String,
      sport: $enumDecode(_$GoalSportEnumMap, json['sport']),
      date: DateTime.parse(json['date'] as String),
      minutes: (json['minutes'] as num).toInt(),
      tss: (json['tss'] as num).toInt(),
      blocks: (json['blocks'] as List<dynamic>)
          .map((e) => SessionBlockModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      modes:
          (json['modes'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$SessionModeEnumMap, e))
              .toList() ??
          const [SessionMode.indoor, SessionMode.outdoor],
      status:
          $enumDecodeNullable(_$SessionStatusEnumMap, json['status']) ??
          SessionStatus.planned,
      previousStatus: $enumDecodeNullable(
        _$SessionStatusEnumMap,
        json['previous_status'],
      ),
      doneAt: json['done_at'] == null
          ? null
          : DateTime.parse(json['done_at'] as String),
      skipReason: json['skip_reason'] as String?,
      name: json['name'] as String?,
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$PlannedSessionModelToJson(
  PlannedSessionModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'sport': _$GoalSportEnumMap[instance.sport]!,
  'date': instance.date.toIso8601String(),
  'minutes': instance.minutes,
  'tss': instance.tss,
  'blocks': instance.blocks.map((e) => e.toJson()).toList(),
  'modes': instance.modes.map((e) => _$SessionModeEnumMap[e]!).toList(),
  'status': _$SessionStatusEnumMap[instance.status]!,
  'previous_status': _$SessionStatusEnumMap[instance.previousStatus],
  'done_at': instance.doneAt?.toIso8601String(),
  'skip_reason': instance.skipReason,
  'name': instance.name,
  'distance_km': instance.distanceKm,
};

const _$GoalSportEnumMap = {
  GoalSport.cycling: 'cycling',
  GoalSport.running: 'running',
};

const _$SessionModeEnumMap = {
  SessionMode.indoor: 'indoor',
  SessionMode.outdoor: 'outdoor',
};

const _$SessionStatusEnumMap = {
  SessionStatus.planned: 'planned',
  SessionStatus.done: 'done',
  SessionStatus.skipped: 'skipped',
};
