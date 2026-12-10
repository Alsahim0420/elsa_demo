import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/recovery.dart';

part 'recovery_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class RecoveryMetricModel {
  const RecoveryMetricModel({
    required this.kind,
    required this.value,
    required this.min,
    required this.max,
    this.source,
  });

  factory RecoveryMetricModel.fromJson(Map<String, dynamic> json) =>
      _$RecoveryMetricModelFromJson(json);

  final RecoveryMetricKind kind;
  final double value;
  final double min;
  final double max;
  final String? source;

  Map<String, dynamic> toJson() => _$RecoveryMetricModelToJson(this);

  RecoveryMetric toEntity() => RecoveryMetric(
    kind: kind,
    value: value,
    min: min,
    max: max,
    source: source,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RecoveryStatusModel {
  const RecoveryStatusModel({required this.hasDevice, this.metrics = const []});

  factory RecoveryStatusModel.fromJson(Map<String, dynamic> json) =>
      _$RecoveryStatusModelFromJson(json);

  final bool hasDevice;
  final List<RecoveryMetricModel> metrics;

  Map<String, dynamic> toJson() => _$RecoveryStatusModelToJson(this);

  RecoveryStatus toEntity() => RecoveryStatus(
    hasDevice: hasDevice,
    metrics: [for (final m in metrics) m.toEntity()],
  );
}

/// Cuerpo de «Guardar» en «Completa tus métricas».
@JsonSerializable(fieldRename: FieldRename.snake)
class RecoveryEntryModel {
  const RecoveryEntryModel({
    required this.sleepHours,
    required this.restingHr,
    required this.hrv,
  });

  factory RecoveryEntryModel.fromEntity(RecoveryEntry e) => RecoveryEntryModel(
    sleepHours: e.sleepHours,
    restingHr: e.restingHr,
    hrv: e.hrv,
  );

  factory RecoveryEntryModel.fromJson(Map<String, dynamic> json) =>
      _$RecoveryEntryModelFromJson(json);

  final double sleepHours;
  final int restingHr;
  final int hrv;

  Map<String, dynamic> toJson() => _$RecoveryEntryModelToJson(this);
}
