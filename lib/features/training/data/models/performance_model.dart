import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/performance.dart';

part 'performance_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class PerformanceModel {
  const PerformanceModel({
    required this.readiness,
    required this.fitness,
    required this.fatigue,
    required this.form,
    required this.acwr,
    this.rampUp = 0,
  });

  factory PerformanceModel.fromJson(Map<String, dynamic> json) =>
      _$PerformanceModelFromJson(json);

  final Readiness readiness;
  final int fitness;
  final int fatigue;
  final int form;
  final double acwr;
  final int rampUp;

  Map<String, dynamic> toJson() => _$PerformanceModelToJson(this);

  PerformanceSnapshot toEntity() => PerformanceSnapshot(
    readiness: readiness,
    fitness: fitness,
    fatigue: fatigue,
    form: form,
    acwr: acwr,
    rampUp: rampUp,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class PerformancePointModel {
  const PerformancePointModel({
    required this.date,
    required this.fitness,
    required this.fatigue,
    required this.form,
    required this.acwr,
  });

  factory PerformancePointModel.fromJson(Map<String, dynamic> json) =>
      _$PerformancePointModelFromJson(json);

  final DateTime date;
  final double fitness;
  final double fatigue;
  final double form;
  final double acwr;

  Map<String, dynamic> toJson() => _$PerformancePointModelToJson(this);

  PerformancePoint toEntity() => PerformancePoint(
    date: date,
    fitness: fitness,
    fatigue: fatigue,
    form: form,
    acwr: acwr,
  );
}
