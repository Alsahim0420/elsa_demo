import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/profile_summary.dart';
import '../../domain/entities/training_zones.dart';

part 'profile_summary_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class ProfileStatsModel {
  const ProfileStatsModel({
    this.distanceKm = 0,
    this.minutes = 0,
    this.elevationM = 0,
    this.activities = 0,
    this.events = 0,
    this.challenges = 0,
  });

  factory ProfileStatsModel.fromJson(Map<String, dynamic> json) =>
      _$ProfileStatsModelFromJson(json);

  final double distanceKm;
  final int minutes;
  final int elevationM;
  final int activities;
  final int events;
  final int challenges;

  Map<String, dynamic> toJson() => _$ProfileStatsModelToJson(this);

  ProfileStats toEntity() => ProfileStats(
    distanceKm: distanceKm,
    minutes: minutes,
    elevationM: elevationM,
    activities: activities,
    events: events,
    challenges: challenges,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class RecentActivityModel {
  const RecentActivityModel({
    required this.name,
    required this.sport,
    required this.distanceKm,
    required this.minutes,
    required this.date,
  });

  factory RecentActivityModel.fromJson(Map<String, dynamic> json) =>
      _$RecentActivityModelFromJson(json);

  final String name;
  final ProfileSport sport;
  final double distanceKm;
  final int minutes;
  final DateTime date;

  Map<String, dynamic> toJson() => _$RecentActivityModelToJson(this);

  RecentActivity toEntity() => RecentActivity(
    name: name,
    sport: sport,
    distanceKm: distanceKm,
    minutes: minutes,
    date: date,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ClubMembershipModel {
  const ClubMembershipModel({required this.name, required this.role});

  factory ClubMembershipModel.fromJson(Map<String, dynamic> json) =>
      _$ClubMembershipModelFromJson(json);

  final String name;
  final ClubRole role;

  Map<String, dynamic> toJson() => _$ClubMembershipModelToJson(this);

  ClubMembership toEntity() => ClubMembership(name: name, role: role);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ProfileSummaryModel {
  const ProfileSummaryModel({
    this.streakDays = 0,
    this.following = 0,
    this.followers = 0,
    this.stats = const ProfileStatsModel(),
    this.recent = const [],
    this.clubs = const [],
  });

  factory ProfileSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$ProfileSummaryModelFromJson(json);

  final int streakDays;
  final int following;
  final int followers;
  final ProfileStatsModel stats;
  final List<RecentActivityModel> recent;
  final List<ClubMembershipModel> clubs;

  Map<String, dynamic> toJson() => _$ProfileSummaryModelToJson(this);

  ProfileSummary toEntity() => ProfileSummary(
    streakDays: streakDays,
    following: following,
    followers: followers,
    stats: stats.toEntity(),
    recent: [for (final r in recent) r.toEntity()],
    clubs: [for (final c in clubs) c.toEntity()],
  );
}
