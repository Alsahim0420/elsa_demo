// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_goal_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActiveGoalModel _$ActiveGoalModelFromJson(Map<String, dynamic> json) =>
    ActiveGoalModel(
      goal: GoalModel.fromJson(json['goal'] as Map<String, dynamic>),
      planStartedOn: DateTime.parse(json['plan_started_on'] as String),
    );

Map<String, dynamic> _$ActiveGoalModelToJson(ActiveGoalModel instance) =>
    <String, dynamic>{
      'goal': instance.goal.toJson(),
      'plan_started_on': instance.planStartedOn.toIso8601String(),
    };
