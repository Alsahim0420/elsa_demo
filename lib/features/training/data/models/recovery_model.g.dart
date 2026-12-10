// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recovery_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecoveryMetricModel _$RecoveryMetricModelFromJson(Map<String, dynamic> json) =>
    RecoveryMetricModel(
      kind: $enumDecode(_$RecoveryMetricKindEnumMap, json['kind']),
      value: (json['value'] as num).toDouble(),
      min: (json['min'] as num).toDouble(),
      max: (json['max'] as num).toDouble(),
      source: json['source'] as String?,
    );

Map<String, dynamic> _$RecoveryMetricModelToJson(
  RecoveryMetricModel instance,
) => <String, dynamic>{
  'kind': _$RecoveryMetricKindEnumMap[instance.kind]!,
  'value': instance.value,
  'min': instance.min,
  'max': instance.max,
  'source': instance.source,
};

const _$RecoveryMetricKindEnumMap = {
  RecoveryMetricKind.hrv: 'hrv',
  RecoveryMetricKind.restingHr: 'restingHr',
  RecoveryMetricKind.sleep: 'sleep',
};

RecoveryStatusModel _$RecoveryStatusModelFromJson(Map<String, dynamic> json) =>
    RecoveryStatusModel(
      hasDevice: json['has_device'] as bool,
      metrics:
          (json['metrics'] as List<dynamic>?)
              ?.map(
                (e) => RecoveryMetricModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

Map<String, dynamic> _$RecoveryStatusModelToJson(
  RecoveryStatusModel instance,
) => <String, dynamic>{
  'has_device': instance.hasDevice,
  'metrics': instance.metrics.map((e) => e.toJson()).toList(),
};

RecoveryEntryModel _$RecoveryEntryModelFromJson(Map<String, dynamic> json) =>
    RecoveryEntryModel(
      sleepHours: (json['sleep_hours'] as num).toDouble(),
      restingHr: (json['resting_hr'] as num).toInt(),
      hrv: (json['hrv'] as num).toInt(),
    );

Map<String, dynamic> _$RecoveryEntryModelToJson(RecoveryEntryModel instance) =>
    <String, dynamic>{
      'sleep_hours': instance.sleepHours,
      'resting_hr': instance.restingHr,
      'hrv': instance.hrv,
    };
