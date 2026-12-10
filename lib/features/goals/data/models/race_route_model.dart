import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/race_route.dart';

part 'race_route_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class RoutePointModel {
  const RoutePointModel({required this.distanceKm, required this.elevationM});

  factory RoutePointModel.fromJson(Map<String, dynamic> json) =>
      _$RoutePointModelFromJson(json);

  final double distanceKm;
  final double elevationM;

  Map<String, dynamic> toJson() => _$RoutePointModelToJson(this);

  RoutePoint toEntity() => RoutePoint(distanceKm, elevationM);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RaceRouteModel {
  const RaceRouteModel({
    required this.name,
    required this.distanceKm,
    this.id,
    this.elevationGainM,
    this.profile = const [],
  });

  factory RaceRouteModel.fromJson(Map<String, dynamic> json) =>
      _$RaceRouteModelFromJson(json);

  factory RaceRouteModel.fromEntity(RaceRoute r) => RaceRouteModel(
    id: r.id,
    name: r.name,
    distanceKm: r.distanceKm,
    elevationGainM: r.elevationGainM,
    profile: [
      for (final p in r.profile)
        RoutePointModel(distanceKm: p.distanceKm, elevationM: p.elevationM),
    ],
  );

  final String? id;
  final String name;
  final double distanceKm;
  final int? elevationGainM;
  final List<RoutePointModel> profile;

  Map<String, dynamic> toJson() => _$RaceRouteModelToJson(this);

  RaceRoute toEntity() => RaceRoute(
    id: id,
    name: name,
    distanceKm: distanceKm,
    elevationGainM: elevationGainM,
    profile: [for (final p in profile) p.toEntity()],
  );
}
