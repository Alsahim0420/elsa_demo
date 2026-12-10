// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_highlights_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommunityEventModel _$CommunityEventModelFromJson(Map<String, dynamic> json) =>
    CommunityEventModel(
      id: json['id'] as String,
      name: json['name'] as String,
      date: DateTime.parse(json['date'] as String),
      inRaceWindow: json['in_race_window'] as bool? ?? false,
    );

Map<String, dynamic> _$CommunityEventModelToJson(
  CommunityEventModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'date': instance.date.toIso8601String(),
  'in_race_window': instance.inRaceWindow,
};

HomeHighlightsModel _$HomeHighlightsModelFromJson(Map<String, dynamic> json) =>
    HomeHighlightsModel(
      coachMessage: json['coach_message'] as String,
      event: json['event'] == null
          ? null
          : CommunityEventModel.fromJson(json['event'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$HomeHighlightsModelToJson(
  HomeHighlightsModel instance,
) => <String, dynamic>{
  'coach_message': instance.coachMessage,
  'event': instance.event?.toJson(),
};
