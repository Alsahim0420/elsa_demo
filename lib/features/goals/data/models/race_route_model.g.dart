// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'race_route_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoutePointModel _$RoutePointModelFromJson(Map<String, dynamic> json) =>
    RoutePointModel(
      distanceKm: (json['distance_km'] as num).toDouble(),
      elevationM: (json['elevation_m'] as num).toDouble(),
    );

Map<String, dynamic> _$RoutePointModelToJson(RoutePointModel instance) =>
    <String, dynamic>{
      'distance_km': instance.distanceKm,
      'elevation_m': instance.elevationM,
    };

RaceRouteModel _$RaceRouteModelFromJson(Map<String, dynamic> json) =>
    RaceRouteModel(
      name: json['name'] as String,
      distanceKm: (json['distance_km'] as num).toDouble(),
      id: json['id'] as String?,
      elevationGainM: (json['elevation_gain_m'] as num?)?.toInt(),
      profile:
          (json['profile'] as List<dynamic>?)
              ?.map((e) => RoutePointModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$RaceRouteModelToJson(RaceRouteModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'distance_km': instance.distanceKm,
      'elevation_gain_m': instance.elevationGainM,
      'profile': instance.profile.map((e) => e.toJson()).toList(),
    };
