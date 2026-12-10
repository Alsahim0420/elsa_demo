// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_plan_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrainingPlanSummaryModel _$TrainingPlanSummaryModelFromJson(
  Map<String, dynamic> json,
) => TrainingPlanSummaryModel(
  goalName: json['goal_name'] as String,
  daysPerWeek: (json['days_per_week'] as num).toInt(),
  weeklyHours: (json['weekly_hours'] as num).toDouble(),
  initialFtpWatts: (json['initial_ftp_watts'] as num).toInt(),
);

Map<String, dynamic> _$TrainingPlanSummaryModelToJson(
  TrainingPlanSummaryModel instance,
) => <String, dynamic>{
  'goal_name': instance.goalName,
  'days_per_week': instance.daysPerWeek,
  'weekly_hours': instance.weeklyHours,
  'initial_ftp_watts': instance.initialFtpWatts,
};
