import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/training.dart';

part 'training_plan_summary_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class TrainingPlanSummaryModel {
  const TrainingPlanSummaryModel({
    required this.goalName,
    required this.daysPerWeek,
    required this.weeklyHours,
    required this.initialFtpWatts,
  });

  factory TrainingPlanSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$TrainingPlanSummaryModelFromJson(json);

  factory TrainingPlanSummaryModel.fromEntity(TrainingPlanSummary p) =>
      TrainingPlanSummaryModel(
        goalName: p.goalName,
        daysPerWeek: p.daysPerWeek,
        weeklyHours: p.weeklyHours,
        initialFtpWatts: p.initialFtpWatts,
      );

  final String goalName;
  final int daysPerWeek;
  final double weeklyHours;
  final int initialFtpWatts;

  Map<String, dynamic> toJson() => _$TrainingPlanSummaryModelToJson(this);

  TrainingPlanSummary toEntity() => TrainingPlanSummary(
    goalName: goalName,
    daysPerWeek: daysPerWeek,
    weeklyHours: weeklyHours,
    initialFtpWatts: initialFtpWatts,
  );
}
