import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/ranking.dart';

part 'goal_ranking_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class RankingEntryModel {
  const RankingEntryModel({
    required this.position,
    required this.value,
    this.name,
  });

  factory RankingEntryModel.fromJson(Map<String, dynamic> json) =>
      _$RankingEntryModelFromJson(json);

  final int position;

  /// `null` en la fila de la persona.
  final String? name;
  final double value;

  Map<String, dynamic> toJson() => _$RankingEntryModelToJson(this);

  RankingEntry toEntity() =>
      RankingEntry(position: position, name: name, value: value);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class GoalRankingModel {
  const GoalRankingModel({required this.entries, this.statsHidden = false});

  factory GoalRankingModel.fromJson(Map<String, dynamic> json) =>
      _$GoalRankingModelFromJson(json);

  final List<RankingEntryModel> entries;
  final bool statsHidden;

  Map<String, dynamic> toJson() => _$GoalRankingModelToJson(this);

  GoalRanking toEntity() => GoalRanking(
    entries: [for (final e in entries) e.toEntity()],
    statsHidden: statsHidden,
  );
}
