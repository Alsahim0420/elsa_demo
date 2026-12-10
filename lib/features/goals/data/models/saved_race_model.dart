import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/own_race.dart';
import 'goal_model.dart';

part 'saved_race_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class SavedRaceModel {
  const SavedRaceModel({
    required this.goal,
    required this.startHour,
    required this.startMinute,
    required this.weekHours,
    required this.planOpensOn,
  });

  factory SavedRaceModel.fromJson(Map<String, dynamic> json) =>
      _$SavedRaceModelFromJson(json);

  final GoalModel goal;
  final int startHour;
  final int startMinute;
  final List<double> weekHours;
  final DateTime planOpensOn;

  Map<String, dynamic> toJson() => _$SavedRaceModelToJson(this);

  SavedRace toEntity() => SavedRace(
    goal: goal.toEntity(),
    startTime: RaceStartTime(startHour, startMinute),
    weekHours: weekHours,
    planOpensOn: planOpensOn,
  );
}
