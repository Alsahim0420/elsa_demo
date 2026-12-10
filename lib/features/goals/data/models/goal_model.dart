import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/goal.dart';
import 'race_route_model.dart';

part 'goal_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class GoalModel {
  const GoalModel({
    required this.id,
    required this.name,
    required this.sport,
    required this.date,
    required this.city,
    required this.distanceKm,
    this.elevationGainM,
    this.origin = GoalOrigin.official,
    this.proposedBy,
    this.route,
    this.joined = false,
  });

  factory GoalModel.fromJson(Map<String, dynamic> json) =>
      _$GoalModelFromJson(json);

  final String id;
  final String name;
  final GoalSport sport;
  final DateTime date;
  final String city;
  final double distanceKm;
  final int? elevationGainM;
  final GoalOrigin origin;
  final String? proposedBy;
  final RaceRouteModel? route;
  final bool joined;

  Map<String, dynamic> toJson() => _$GoalModelToJson(this);

  GoalModel copyWith({bool? joined, DateTime? date}) => GoalModel(
    id: id,
    name: name,
    sport: sport,
    date: date ?? this.date,
    city: city,
    distanceKm: distanceKm,
    elevationGainM: elevationGainM,
    origin: origin,
    proposedBy: proposedBy,
    route: route,
    joined: joined ?? this.joined,
  );

  Goal toEntity() => Goal(
    id: id,
    name: name,
    sport: sport,
    date: date,
    city: city,
    distanceKm: distanceKm,
    elevationGainM: elevationGainM,
    origin: origin,
    proposedBy: proposedBy,
    route: route?.toEntity(),
    joined: joined,
  );
}
