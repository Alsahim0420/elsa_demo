import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/goal.dart';
import '../../domain/entities/session.dart';

part 'planned_session_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class SessionBlockModel {
  const SessionBlockModel({
    required this.kind,
    required this.minutes,
    required this.zone,
  });

  factory SessionBlockModel.fromJson(Map<String, dynamic> json) =>
      _$SessionBlockModelFromJson(json);

  final SessionBlockKind kind;
  final int minutes;
  final int zone;

  Map<String, dynamic> toJson() => _$SessionBlockModelToJson(this);

  SessionBlock toEntity() =>
      SessionBlock(kind: kind, minutes: minutes, zone: zone);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class PlannedSessionModel {
  const PlannedSessionModel({
    required this.id,
    required this.sport,
    required this.date,
    required this.minutes,
    required this.tss,
    required this.blocks,
    this.modes = const [SessionMode.indoor, SessionMode.outdoor],
    this.status = SessionStatus.planned,
    this.previousStatus,
    this.doneAt,
    this.skipReason,
    this.name,
    this.distanceKm,
  });

  factory PlannedSessionModel.fromJson(Map<String, dynamic> json) =>
      _$PlannedSessionModelFromJson(json);

  final String id;
  final GoalSport sport;
  final DateTime date;
  final int minutes;
  final int tss;
  final List<SessionBlockModel> blocks;
  final List<SessionMode> modes;
  final SessionStatus status;

  /// Estado antes de marcarla como hecha (para deshacer).
  final SessionStatus? previousStatus;
  final DateTime? doneAt;
  final String? skipReason;
  final String? name;
  final double? distanceKm;

  Map<String, dynamic> toJson() => _$PlannedSessionModelToJson(this);

  /// Con [minutes] el bloque principal absorbe la diferencia.
  PlannedSessionModel copyWith({
    DateTime? date,
    int? tss,
    int? minutes,
    SessionStatus? status,
    SessionStatus? Function()? previousStatus,
    DateTime? Function()? doneAt,
    String? Function()? skipReason,
  }) => PlannedSessionModel(
    id: id,
    sport: sport,
    date: date ?? this.date,
    minutes: minutes ?? this.minutes,
    tss: tss ?? this.tss,
    blocks: minutes == null ? blocks : _resized(minutes),
    modes: modes,
    status: status ?? this.status,
    previousStatus: previousStatus != null
        ? previousStatus()
        : this.previousStatus,
    doneAt: doneAt != null ? doneAt() : this.doneAt,
    skipReason: skipReason != null ? skipReason() : this.skipReason,
    name: name,
    distanceKm: distanceKm,
  );

  List<SessionBlockModel> _resized(int total) {
    final main = blocks.indexWhere((b) => b.kind == SessionBlockKind.main);
    if (main < 0) return blocks;
    final b = blocks[main];
    final rest = minutes - b.minutes;
    return [
      for (var i = 0; i < blocks.length; i++)
        if (i == main)
          SessionBlockModel(
            kind: b.kind,
            minutes: (total - rest).clamp(5, total),
            zone: b.zone,
          )
        else
          blocks[i],
    ];
  }

  PlannedSession toEntity() => PlannedSession(
    id: id,
    sport: sport,
    date: date,
    minutes: minutes,
    tss: tss,
    blocks: [for (final b in blocks) b.toEntity()],
    modes: modes,
    status: status,
    doneAt: doneAt,
    skipReason: skipReason,
    name: name,
    distanceKm: distanceKm,
  );
}
