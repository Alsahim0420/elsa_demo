import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/goal.dart';
import '../../domain/entities/race_plan.dart';

part 'race_plan_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class RaceSegmentModel {
  const RaceSegmentModel({
    required this.fromKm,
    required this.toKm,
    required this.paceSeconds,
  });

  factory RaceSegmentModel.fromJson(Map<String, dynamic> json) =>
      _$RaceSegmentModelFromJson(json);

  final int fromKm;
  final int toKm;
  final int paceSeconds;

  Map<String, dynamic> toJson() => _$RaceSegmentModelToJson(this);

  RaceSegment toEntity() =>
      RaceSegment(fromKm: fromKm, toKm: toKm, paceSeconds: paceSeconds);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class RaceMilestoneModel {
  const RaceMilestoneModel({
    required this.km,
    required this.fuel,
    this.waterMl,
  });

  factory RaceMilestoneModel.fromJson(Map<String, dynamic> json) =>
      _$RaceMilestoneModelFromJson(json);

  final int km;
  final RaceFuel fuel;
  final int? waterMl;

  Map<String, dynamic> toJson() => _$RaceMilestoneModelToJson(this);

  RaceMilestone toEntity() =>
      RaceMilestone(km: km, fuel: fuel, waterMl: waterMl);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class HydrationHourModel {
  const HydrationHourModel({
    required this.hour,
    required this.ml,
    this.electrolytes = false,
  });

  factory HydrationHourModel.fromJson(Map<String, dynamic> json) =>
      _$HydrationHourModelFromJson(json);

  final int hour;
  final int ml;
  final bool electrolytes;

  Map<String, dynamic> toJson() => _$HydrationHourModelToJson(this);

  HydrationHour toEntity() =>
      HydrationHour(hour: hour, ml: ml, electrolytes: electrolytes);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class NutritionHourModel {
  const NutritionHourModel({
    required this.hour,
    required this.gels,
    required this.gramsPerGel,
  });

  factory NutritionHourModel.fromJson(Map<String, dynamic> json) =>
      _$NutritionHourModelFromJson(json);

  final int hour;
  final int gels;
  final int gramsPerGel;

  Map<String, dynamic> toJson() => _$NutritionHourModelToJson(this);

  NutritionHour toEntity() =>
      NutritionHour(hour: hour, gels: gels, gramsPerGel: gramsPerGel);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RacePlanModel {
  const RacePlanModel({
    required this.goalId,
    required this.goalName,
    required this.sport,
    required this.raceDate,
    required this.distanceKm,
    required this.targetTimeSeconds,
    required this.paceSeconds,
    required this.segments,
    this.milestones = const [],
    this.hydration = const [],
    this.nutrition = const [],
    this.regenerationsLeft = RacePlan.maxRegenerations,
  });

  factory RacePlanModel.fromJson(Map<String, dynamic> json) =>
      _$RacePlanModelFromJson(json);

  final String goalId;
  final String goalName;
  final GoalSport sport;
  final DateTime raceDate;
  final double distanceKm;
  final int targetTimeSeconds;
  final int paceSeconds;
  final List<RaceSegmentModel> segments;
  final List<RaceMilestoneModel> milestones;
  final List<HydrationHourModel> hydration;
  final List<NutritionHourModel> nutrition;
  final int regenerationsLeft;

  Map<String, dynamic> toJson() => _$RacePlanModelToJson(this);

  RacePlanModel copyWith({
    DateTime? raceDate,
    int? targetTimeSeconds,
    int? paceSeconds,
    int? regenerationsLeft,
  }) => RacePlanModel(
    goalId: goalId,
    goalName: goalName,
    sport: sport,
    raceDate: raceDate ?? this.raceDate,
    distanceKm: distanceKm,
    targetTimeSeconds: targetTimeSeconds ?? this.targetTimeSeconds,
    paceSeconds: paceSeconds ?? this.paceSeconds,
    segments: segments,
    milestones: milestones,
    hydration: hydration,
    nutrition: nutrition,
    regenerationsLeft: regenerationsLeft ?? this.regenerationsLeft,
  );

  RacePlan toEntity() => RacePlan(
    goalId: goalId,
    goalName: goalName,
    sport: sport,
    raceDate: raceDate,
    distanceKm: distanceKm,
    targetTime: Duration(seconds: targetTimeSeconds),
    paceSeconds: paceSeconds,
    segments: [for (final s in segments) s.toEntity()],
    milestones: [for (final m in milestones) m.toEntity()],
    hydration: [for (final h in hydration) h.toEntity()],
    nutrition: [for (final n in nutrition) n.toEntity()],
    regenerationsLeft: regenerationsLeft,
  );
}
