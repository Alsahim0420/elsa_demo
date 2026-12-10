import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/training.dart';

part 'training_draft_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class TrainingDraftModel {
  const TrainingDraftModel({
    this.step = WizardStep.goal,
    this.sport = Sport.cycling,
    this.intent,
    this.goalId,
    this.goalName,
    this.days = const [],
    this.warmUpMinutes = 15,
  });

  factory TrainingDraftModel.fromJson(Map<String, dynamic> json) =>
      _$TrainingDraftModelFromJson(json);

  factory TrainingDraftModel.fromEntity(TrainingDraft d) => TrainingDraftModel(
    step: d.step,
    sport: d.sport,
    intent: d.intent,
    goalId: d.goalId,
    goalName: d.goalName,
    days: d.days.toList()..sort((a, b) => a.index - b.index),
    warmUpMinutes: d.warmUpMinutes,
  );

  final WizardStep step;
  final Sport sport;
  final TrainingIntent? intent;
  final String? goalId;
  final String? goalName;
  final List<Weekday> days;
  final int warmUpMinutes;

  Map<String, dynamic> toJson() => _$TrainingDraftModelToJson(this);

  TrainingDraft toEntity() => TrainingDraft(
    step: step,
    sport: sport,
    intent: intent,
    goalId: goalId,
    goalName: goalName,
    days: days.toSet(),
    warmUpMinutes: warmUpMinutes,
  );
}
