// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileStatsModel _$ProfileStatsModelFromJson(Map<String, dynamic> json) =>
    ProfileStatsModel(
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0,
      minutes: (json['minutes'] as num?)?.toInt() ?? 0,
      elevationM: (json['elevation_m'] as num?)?.toInt() ?? 0,
      activities: (json['activities'] as num?)?.toInt() ?? 0,
      events: (json['events'] as num?)?.toInt() ?? 0,
      challenges: (json['challenges'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$ProfileStatsModelToJson(ProfileStatsModel instance) =>
    <String, dynamic>{
      'distance_km': instance.distanceKm,
      'minutes': instance.minutes,
      'elevation_m': instance.elevationM,
      'activities': instance.activities,
      'events': instance.events,
      'challenges': instance.challenges,
    };

RecentActivityModel _$RecentActivityModelFromJson(Map<String, dynamic> json) =>
    RecentActivityModel(
      name: json['name'] as String,
      sport: $enumDecode(_$ProfileSportEnumMap, json['sport']),
      distanceKm: (json['distance_km'] as num).toDouble(),
      minutes: (json['minutes'] as num).toInt(),
      date: DateTime.parse(json['date'] as String),
    );

Map<String, dynamic> _$RecentActivityModelToJson(
  RecentActivityModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'sport': _$ProfileSportEnumMap[instance.sport]!,
  'distance_km': instance.distanceKm,
  'minutes': instance.minutes,
  'date': instance.date.toIso8601String(),
};

const _$ProfileSportEnumMap = {
  ProfileSport.cycling: 'cycling',
  ProfileSport.running: 'running',
  ProfileSport.swimming: 'swimming',
};

ClubMembershipModel _$ClubMembershipModelFromJson(Map<String, dynamic> json) =>
    ClubMembershipModel(
      name: json['name'] as String,
      role: $enumDecode(_$ClubRoleEnumMap, json['role']),
    );

Map<String, dynamic> _$ClubMembershipModelToJson(
  ClubMembershipModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'role': _$ClubRoleEnumMap[instance.role]!,
};

const _$ClubRoleEnumMap = {ClubRole.member: 'member', ClubRole.admin: 'admin'};

ProfileSummaryModel _$ProfileSummaryModelFromJson(
  Map<String, dynamic> json,
) => ProfileSummaryModel(
  streakDays: (json['streak_days'] as num?)?.toInt() ?? 0,
  following: (json['following'] as num?)?.toInt() ?? 0,
  followers: (json['followers'] as num?)?.toInt() ?? 0,
  stats: json['stats'] == null
      ? const ProfileStatsModel()
      : ProfileStatsModel.fromJson(json['stats'] as Map<String, dynamic>),
  recent:
      (json['recent'] as List<dynamic>?)
          ?.map((e) => RecentActivityModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  clubs:
      (json['clubs'] as List<dynamic>?)
          ?.map((e) => ClubMembershipModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$ProfileSummaryModelToJson(
  ProfileSummaryModel instance,
) => <String, dynamic>{
  'streak_days': instance.streakDays,
  'following': instance.following,
  'followers': instance.followers,
  'stats': instance.stats.toJson(),
  'recent': instance.recent.map((e) => e.toJson()).toList(),
  'clubs': instance.clubs.map((e) => e.toJson()).toList(),
};
