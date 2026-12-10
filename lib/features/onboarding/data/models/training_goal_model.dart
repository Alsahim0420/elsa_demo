import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/training.dart';

part 'training_goal_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class TrainingGoalModel {
  const TrainingGoalModel({
    required this.id,
    required this.name,
    required this.sport,
    required this.intent,
    this.description,
  });

  factory TrainingGoalModel.fromJson(Map<String, dynamic> json) =>
      _$TrainingGoalModelFromJson(json);

  final String id;
  final String name;
  final Sport sport;
  final TrainingIntent intent;
  final String? description;

  Map<String, dynamic> toJson() => _$TrainingGoalModelToJson(this);

  TrainingGoal toEntity() => TrainingGoal(
    id: id,
    name: name,
    sport: sport,
    intent: intent,
    description: description,
  );
}
