import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/goal.dart';
import 'goal_model.dart';

part 'active_goal_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ActiveGoalModel {
  const ActiveGoalModel({required this.goal, required this.planStartedOn});

  factory ActiveGoalModel.fromJson(Map<String, dynamic> json) =>
      _$ActiveGoalModelFromJson(json);

  final GoalModel goal;
  final DateTime planStartedOn;

  Map<String, dynamic> toJson() => _$ActiveGoalModelToJson(this);

  ActiveGoal toEntity() =>
      ActiveGoal(goal: goal.toEntity(), planStartedOn: planStartedOn);
}
