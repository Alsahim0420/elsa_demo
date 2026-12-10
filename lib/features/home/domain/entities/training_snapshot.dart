import '../../../goals/domain/entities/goal.dart';
import '../../../goals/domain/entities/session.dart';

/// Lo que Inicio muestra del entreno: cuenta regresiva del objetivo, la
/// sesión de hoy y el avance de la semana.
class TrainingSnapshot {
  const TrainingSnapshot({
    this.activeGoal,
    this.todaySession,
    this.weekProgress = 0,
  });

  /// `null` si la persona aún no tiene objetivo (cuenta nueva).
  final ActiveGoal? activeGoal;

  /// Sesión de hoy; `null` si hoy es día de descanso.
  final PlannedSession? todaySession;

  /// Minutos hechos sobre los planeados de la semana, de 0 a 1.
  final double weekProgress;

  bool get hasGoal => activeGoal != null;
  bool get isRestDay => hasGoal && todaySession == null;

  /// Avance de la semana: minutos de sesiones hechas sobre el total.
  static double weekProgressOf(List<PlannedSession> week) {
    final total = week.fold<int>(0, (sum, s) => sum + s.minutes);
    if (total == 0) return 0;
    final done = week
        .where((s) => s.status == SessionStatus.done)
        .fold<int>(0, (sum, s) => sum + s.minutes);
    return done / total;
  }
}
