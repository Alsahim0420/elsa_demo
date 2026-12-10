import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/zones.dart';

part 'week_zones_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class HeartRateZoneModel {
  const HeartRateZoneModel({
    required this.number,
    required this.fromBpm,
    required this.toBpm,
    required this.share,
  });

  factory HeartRateZoneModel.fromJson(Map<String, dynamic> json) =>
      _$HeartRateZoneModelFromJson(json);

  final int number;
  final int fromBpm;
  final int toBpm;
  final double share;

  Map<String, dynamic> toJson() => _$HeartRateZoneModelToJson(this);

  HeartRateZone toEntity() => HeartRateZone(
    number: number,
    fromBpm: fromBpm,
    toBpm: toBpm,
    share: share,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class WeekZonesModel {
  const WeekZonesModel({required this.maxHr, required this.zones});

  factory WeekZonesModel.fromJson(Map<String, dynamic> json) =>
      _$WeekZonesModelFromJson(json);

  final int maxHr;
  final List<HeartRateZoneModel> zones;

  Map<String, dynamic> toJson() => _$WeekZonesModelToJson(this);

  WeekZones toEntity() =>
      WeekZones(maxHr: maxHr, zones: [for (final z in zones) z.toEntity()]);
}
