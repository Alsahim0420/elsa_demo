// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_ranking_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RankingEntryModel _$RankingEntryModelFromJson(Map<String, dynamic> json) =>
    RankingEntryModel(
      position: (json['position'] as num).toInt(),
      value: (json['value'] as num).toDouble(),
      name: json['name'] as String?,
    );

Map<String, dynamic> _$RankingEntryModelToJson(RankingEntryModel instance) =>
    <String, dynamic>{
      'position': instance.position,
      'name': instance.name,
      'value': instance.value,
    };

GoalRankingModel _$GoalRankingModelFromJson(Map<String, dynamic> json) =>
    GoalRankingModel(
      entries: (json['entries'] as List<dynamic>)
          .map((e) => RankingEntryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      statsHidden: json['stats_hidden'] as bool? ?? false,
    );

Map<String, dynamic> _$GoalRankingModelToJson(GoalRankingModel instance) =>
    <String, dynamic>{
      'entries': instance.entries.map((e) => e.toJson()).toList(),
      'stats_hidden': instance.statsHidden,
    };
