import '../../../goals/domain/entities/session.dart';

/// Medida de «Volumen».
enum VolumeMetric { duration, distance, load }

/// Columnas de un día: realizado, planificado y no realizado.
class DayVolume {
  const DayVolume({
    required this.day,
    this.done = 0,
    this.planned = 0,
    this.missed = 0,
  });

  final DateTime day;
  final double done;
  final double planned;
  final double missed;

  bool get isEmpty => done == 0 && planned == 0 && missed == 0;
}

/// Lunes de la semana de [day].
DateTime weekStartOf(DateTime day) =>
    DateTime(day.year, day.month, day.day - (day.weekday - 1));

/// Volumen de una semana, a partir de sus sesiones.
class WeekVolume {
  const WeekVolume({
    required this.weekStart,
    required this.today,
    this.sessions = const [],
  });

  final DateTime weekStart;
  final DateTime today;
  final List<PlannedSession> sessions;

  /// Minutos, km o TSS de una sesión.
  static double valueOf(PlannedSession s, VolumeMetric metric) =>
      switch (metric) {
        VolumeMetric.duration => s.minutes.toDouble(),
        VolumeMetric.distance => s.distanceKm ?? 0,
        VolumeMetric.load => s.tss.toDouble(),
      };

  /// Lo hecho en la semana.
  double done(VolumeMetric metric) => sessions
      .where((s) => s.status == SessionStatus.done)
      .fold(0, (sum, s) => sum + valueOf(s, metric));

  /// Todo lo planificado en la semana (hecho o no).
  double planned(VolumeMetric metric) =>
      sessions.fold(0, (sum, s) => sum + valueOf(s, metric));

  /// Hecho sobre planificado, de 0 a 1 (0 sin plan).
  double compliance(VolumeMetric metric) {
    final p = planned(metric);
    return p == 0 ? 0 : (done(metric) / p).clamp(0.0, 1.0);
  }

  /// Siete días, de lunes a domingo. Una sesión planeada de un día que ya
  /// pasó, o saltada, cuenta como no realizada.
  List<DayVolume> days(VolumeMetric metric) => [
    for (var i = 0; i < 7; i++) _day(i, metric),
  ];

  DayVolume _day(int i, VolumeMetric metric) {
    final day = DateTime(weekStart.year, weekStart.month, weekStart.day + i);
    double done = 0, planned = 0, missed = 0;
    for (final s in sessions) {
      if (s.date.year != day.year ||
          s.date.month != day.month ||
          s.date.day != day.day) {
        continue;
      }
      final v = valueOf(s, metric);
      switch (s.status) {
        case SessionStatus.done:
          done += v;
        case SessionStatus.skipped:
          missed += v;
        case SessionStatus.planned:
          if (day.isBefore(today)) {
            missed += v;
          } else {
            planned += v;
          }
      }
    }
    return DayVolume(day: day, done: done, planned: planned, missed: missed);
  }

  bool get isEmpty => sessions.isEmpty;
  bool get isFuture => weekStart.isAfter(today);
  bool get isCurrent => weekStart == weekStartOf(today);
}
