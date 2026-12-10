// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'performance_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PerformanceModel _$PerformanceModelFromJson(Map<String, dynamic> json) =>
    PerformanceModel(
      readiness: $enumDecode(_$ReadinessEnumMap, json['readiness']),
      fitness: (json['fitness'] as num).toInt(),
      fatigue: (json['fatigue'] as num).toInt(),
      form: (json['form'] as num).toInt(),
      acwr: (json['acwr'] as num).toDouble(),
      rampUp: (json['ramp_up'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PerformanceModelToJson(PerformanceModel instance) =>
    <String, dynamic>{
      'readiness': _$ReadinessEnumMap[instance.readiness]!,
      'fitness': instance.fitness,
      'fatigue': instance.fatigue,
      'form': instance.form,
      'acwr': instance.acwr,
      'ramp_up': instance.rampUp,
    };

const _$ReadinessEnumMap = {
  Readiness.recovering: 'recovering',
  Readiness.optimal: 'optimal',
  Readiness.productive: 'productive',
  Readiness.strained: 'strained',
};

PerformancePointModel _$PerformancePointModelFromJson(
  Map<String, dynamic> json,
) => PerformancePointModel(
  date: DateTime.parse(json['date'] as String),
  fitness: (json['fitness'] as num).toDouble(),
  fatigue: (json['fatigue'] as num).toDouble(),
  form: (json['form'] as num).toDouble(),
  acwr: (json['acwr'] as num).toDouble(),
);

Map<String, dynamic> _$PerformancePointModelToJson(
  PerformancePointModel instance,
) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'fitness': instance.fitness,
  'fatigue': instance.fatigue,
  'form': instance.form,
  'acwr': instance.acwr,
};
