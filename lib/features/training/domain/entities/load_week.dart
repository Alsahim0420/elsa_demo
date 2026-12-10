import '../../../goals/domain/entities/session.dart';

/// Semana del «Calendario de carga»: lo hecho (o lo planificado, si es
/// futura) y sus sesiones para desplegarla día por día.
class LoadWeek {
  const LoadWeek({
    required this.weekStart,
    required this.minutes,
    required this.tss,
    required this.planned,
    this.current = false,
    this.sessions = const [],
  });

  final DateTime weekStart;
  final int minutes;
  final int tss;

  /// Semana futura: los minutos son los planificados.
  final bool planned;

  /// Semana en curso («· abierta»).
  final bool current;
  final List<PlannedSession> sessions;

  DateTime get weekEnd =>
      DateTime(weekStart.year, weekStart.month, weekStart.day + 6);

  /// Sesiones de un día de la semana (0 = lunes).
  List<PlannedSession> sessionsOn(int weekday) {
    final day = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day + weekday,
    );
    return [
      for (final s in sessions)
        if (s.date.year == day.year &&
            s.date.month == day.month &&
            s.date.day == day.day)
          s,
    ];
  }
}
