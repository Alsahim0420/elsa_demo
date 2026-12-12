import 'goal.dart';

enum SessionStatus { planned, done, skipped }

enum SessionMode { indoor, outdoor }

enum SessionBlockKind { warmUp, main, coolDown }

/// Bloque de una sesión («10 min en zona 1»).
class SessionBlock {
  const SessionBlock({
    required this.kind,
    required this.minutes,
    required this.zone,
  });

  final SessionBlockKind kind;
  final int minutes;
  final int zone;
}

/// Sesión del plan de entreno.
class PlannedSession {
  const PlannedSession({
    required this.id,
    required this.sport,
    required this.date,
    required this.minutes,
    required this.tss,
    required this.blocks,
    this.modes = const [SessionMode.indoor, SessionMode.outdoor],
    this.status = SessionStatus.planned,
    this.doneAt,
    this.skipReason,
    this.name,
    this.distanceKm,
  });

  /// Tiempo para deshacer «hecha» («Deshacer · 72h»).
  static const undoWindow = Duration(hours: 72);

  final String id;
  final GoalSport sport;
  final DateTime date;
  final int minutes;

  /// Carga objetivo (TSS).
  final int tss;
  final List<SessionBlock> blocks;
  final List<SessionMode> modes;
  final SessionStatus status;

  /// Cuándo se marcó como hecha.
  final DateTime? doneAt;

  /// Motivo con el que se saltó (lo escribe la persona); `null` si no dio.
  final String? skipReason;

  /// Nombre del entreno («Rodaje Z2»); `null` si el plan no lo trae.
  final String? name;

  /// Distancia prevista o hecha, en km.
  final double? distanceKm;

  /// Zona del bloque principal (la del primero si no hay principal).
  int? get mainZone {
    for (final b in blocks) {
      if (b.kind == SessionBlockKind.main) return b.zone;
    }
    return blocks.isEmpty ? null : blocks.first.zone;
  }

  /// Se puede deshacer «hecha» hasta 72 h después de marcarla.
  bool canUndo(DateTime now) =>
      status == SessionStatus.done &&
      doneAt != null &&
      now.difference(doneAt!) < undoWindow;
}

/// Cambio de una sesión que propone el coach y la persona confirma: carga
/// ([tss]), duración ([minutes]) o día ([date]). Lo que es `null` no cambia.
class SessionAdjustment {
  const SessionAdjustment({this.tss, this.minutes, this.date});

  final int? tss;
  final int? minutes;
  final DateTime? date;
}
