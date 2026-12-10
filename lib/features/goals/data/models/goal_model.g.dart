// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoalModel _$GoalModelFromJson(Map<String, dynamic> json) => GoalModel(
  id: json['id'] as String,
  name: json['name'] as String,
  sport: $enumDecode(_$GoalSportEnumMap, json['sport']),
  date: DateTime.parse(json['date'] as String),
  city: json['city'] as String,
  distanceKm: (json['distance_km'] as num).toDouble(),
  elevationGainM: (json['elevation_gain_m'] as num?)?.toInt(),
  origin:
      $enumDecodeNullable(_$GoalOriginEnumMap, json['origin']) ??
      GoalOrigin.official,
  proposedBy: json['proposed_by'] as String?,
  route: json['route'] == null
      ? null
      : RaceRouteModel.fromJson(json['route'] as Map<String, dynamic>),
  joined: json['joined'] as bool? ?? false,
);

Map<String, dynamic> _$GoalModelToJson(GoalModel instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'sport': _$GoalSportEnumMap[instance.sport]!,
  'date': instance.date.toIso8601String(),
  'city': instance.city,
  'distance_km': instance.distanceKm,
  'elevation_gain_m': instance.elevationGainM,
  'origin': _$GoalOriginEnumMap[instance.origin]!,
  'proposed_by': instance.proposedBy,
  'route': instance.route?.toJson(),
  'joined': instance.joined,
};

const _$GoalSportEnumMap = {
  GoalSport.cycling: 'cycling',
  GoalSport.running: 'running',
};

const _$GoalOriginEnumMap = {
  GoalOrigin.official: 'official',
  GoalOrigin.athlete: 'athlete',
};
