// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'race_plan_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RaceSegmentModel _$RaceSegmentModelFromJson(Map<String, dynamic> json) =>
    RaceSegmentModel(
      fromKm: (json['from_km'] as num).toInt(),
      toKm: (json['to_km'] as num).toInt(),
      paceSeconds: (json['pace_seconds'] as num).toInt(),
    );

Map<String, dynamic> _$RaceSegmentModelToJson(RaceSegmentModel instance) =>
    <String, dynamic>{
      'from_km': instance.fromKm,
      'to_km': instance.toKm,
      'pace_seconds': instance.paceSeconds,
    };

RaceMilestoneModel _$RaceMilestoneModelFromJson(Map<String, dynamic> json) =>
    RaceMilestoneModel(
      km: (json['km'] as num).toInt(),
      fuel: $enumDecode(_$RaceFuelEnumMap, json['fuel']),
      waterMl: (json['water_ml'] as num?)?.toInt(),
    );

Map<String, dynamic> _$RaceMilestoneModelToJson(RaceMilestoneModel instance) =>
    <String, dynamic>{
      'km': instance.km,
      'fuel': _$RaceFuelEnumMap[instance.fuel]!,
      'water_ml': instance.waterMl,
    };

const _$RaceFuelEnumMap = {
  RaceFuel.gel: 'gel',
  RaceFuel.caffeineGel: 'caffeineGel',
};

HydrationHourModel _$HydrationHourModelFromJson(Map<String, dynamic> json) =>
    HydrationHourModel(
      hour: (json['hour'] as num).toInt(),
      ml: (json['ml'] as num).toInt(),
      electrolytes: json['electrolytes'] as bool? ?? false,
    );

Map<String, dynamic> _$HydrationHourModelToJson(HydrationHourModel instance) =>
    <String, dynamic>{
      'hour': instance.hour,
      'ml': instance.ml,
      'electrolytes': instance.electrolytes,
    };

NutritionHourModel _$NutritionHourModelFromJson(Map<String, dynamic> json) =>
    NutritionHourModel(
      hour: (json['hour'] as num).toInt(),
      gels: (json['gels'] as num).toInt(),
      gramsPerGel: (json['grams_per_gel'] as num).toInt(),
    );

Map<String, dynamic> _$NutritionHourModelToJson(NutritionHourModel instance) =>
    <String, dynamic>{
      'hour': instance.hour,
      'gels': instance.gels,
      'grams_per_gel': instance.gramsPerGel,
    };

RacePlanModel _$RacePlanModelFromJson(
  Map<String, dynamic> json,
) => RacePlanModel(
  goalId: json['goal_id'] as String,
  goalName: json['goal_name'] as String,
  sport: $enumDecode(_$GoalSportEnumMap, json['sport']),
  raceDate: DateTime.parse(json['race_date'] as String),
  distanceKm: (json['distance_km'] as num).toDouble(),
  targetTimeSeconds: (json['target_time_seconds'] as num).toInt(),
  paceSeconds: (json['pace_seconds'] as num).toInt(),
  segments: (json['segments'] as List<dynamic>)
      .map((e) => RaceSegmentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  milestones:
      (json['milestones'] as List<dynamic>?)
          ?.map((e) => RaceMilestoneModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  hydration:
      (json['hydration'] as List<dynamic>?)
          ?.map((e) => HydrationHourModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  nutrition:
      (json['nutrition'] as List<dynamic>?)
          ?.map((e) => NutritionHourModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  regenerationsLeft:
      (json['regenerations_left'] as num?)?.toInt() ??
      RacePlan.maxRegenerations,
);

Map<String, dynamic> _$RacePlanModelToJson(RacePlanModel instance) =>
    <String, dynamic>{
      'goal_id': instance.goalId,
      'goal_name': instance.goalName,
      'sport': _$GoalSportEnumMap[instance.sport]!,
      'race_date': instance.raceDate.toIso8601String(),
      'distance_km': instance.distanceKm,
      'target_time_seconds': instance.targetTimeSeconds,
      'pace_seconds': instance.paceSeconds,
      'segments': instance.segments.map((e) => e.toJson()).toList(),
      'milestones': instance.milestones.map((e) => e.toJson()).toList(),
      'hydration': instance.hydration.map((e) => e.toJson()).toList(),
      'nutrition': instance.nutrition.map((e) => e.toJson()).toList(),
      'regenerations_left': instance.regenerationsLeft,
    };

const _$GoalSportEnumMap = {
  GoalSport.cycling: 'cycling',
  GoalSport.running: 'running',
};
