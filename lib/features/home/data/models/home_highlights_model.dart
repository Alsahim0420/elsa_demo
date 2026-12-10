import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/home_highlights.dart';

part 'home_highlights_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class CommunityEventModel {
  const CommunityEventModel({
    required this.id,
    required this.name,
    required this.date,
    this.inRaceWindow = false,
  });

  factory CommunityEventModel.fromJson(Map<String, dynamic> json) =>
      _$CommunityEventModelFromJson(json);

  final String id;
  final String name;
  final DateTime date;
  final bool inRaceWindow;

  Map<String, dynamic> toJson() => _$CommunityEventModelToJson(this);

  CommunityEvent toEntity() => CommunityEvent(
    id: id,
    name: name,
    date: date,
    inRaceWindow: inRaceWindow,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class HomeHighlightsModel {
  const HomeHighlightsModel({required this.coachMessage, this.event});

  factory HomeHighlightsModel.fromJson(Map<String, dynamic> json) =>
      _$HomeHighlightsModelFromJson(json);

  final String coachMessage;
  final CommunityEventModel? event;

  Map<String, dynamic> toJson() => _$HomeHighlightsModelToJson(this);

  HomeHighlights toEntity() =>
      HomeHighlights(coachMessage: coachMessage, event: event?.toEntity());
}
