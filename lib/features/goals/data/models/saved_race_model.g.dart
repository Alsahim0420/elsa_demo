// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_race_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SavedRaceModel _$SavedRaceModelFromJson(Map<String, dynamic> json) =>
    SavedRaceModel(
      goal: GoalModel.fromJson(json['goal'] as Map<String, dynamic>),
      startHour: (json['start_hour'] as num).toInt(),
      startMinute: (json['start_minute'] as num).toInt(),
      weekHours: (json['week_hours'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      planOpensOn: DateTime.parse(json['plan_opens_on'] as String),
    );

Map<String, dynamic> _$SavedRaceModelToJson(SavedRaceModel instance) =>
    <String, dynamic>{
      'goal': instance.goal.toJson(),
      'start_hour': instance.startHour,
      'start_minute': instance.startMinute,
      'week_hours': instance.weekHours,
      'plan_opens_on': instance.planOpensOn.toIso8601String(),
    };
