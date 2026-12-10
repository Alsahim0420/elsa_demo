// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'week_zones_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HeartRateZoneModel _$HeartRateZoneModelFromJson(Map<String, dynamic> json) =>
    HeartRateZoneModel(
      number: (json['number'] as num).toInt(),
      fromBpm: (json['from_bpm'] as num).toInt(),
      toBpm: (json['to_bpm'] as num).toInt(),
      share: (json['share'] as num).toDouble(),
    );

Map<String, dynamic> _$HeartRateZoneModelToJson(HeartRateZoneModel instance) =>
    <String, dynamic>{
      'number': instance.number,
      'from_bpm': instance.fromBpm,
      'to_bpm': instance.toBpm,
      'share': instance.share,
    };

WeekZonesModel _$WeekZonesModelFromJson(Map<String, dynamic> json) =>
    WeekZonesModel(
      maxHr: (json['max_hr'] as num).toInt(),
      zones: (json['zones'] as List<dynamic>)
          .map((e) => HeartRateZoneModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$WeekZonesModelToJson(WeekZonesModel instance) =>
    <String, dynamic>{
      'max_hr': instance.maxHr,
      'zones': instance.zones.map((e) => e.toJson()).toList(),
    };
