import '../entities/challenge.dart';
import '../entities/challenge_query.dart';

enum ChallengePhase {
  upcoming,
  running,
  finished,

  /// Lo cerraron antes de terminar.
  closed,
}

/// Fechas y estado de un reto. Funciones puras: la hora llega por parámetro.
/// El primer y el último día cuentan completos, en hora local.
extension ChallengePeriod on Challenge {
  static DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);

  static int _days(DateTime from, DateTime to) =>
      (day(to).difference(day(from)).inHours / 24).round();

  ChallengePhase phase(DateTime now) {
    if (closedAt != null) return ChallengePhase.closed;
    if (day(now).isAfter(day(end))) return ChallengePhase.finished;
    if (day(now).isBefore(day(start))) return ChallengePhase.upcoming;
    return ChallengePhase.running;
  }

  /// Terminado o cerrado: solo lectura.
  bool isOver(DateTime now) => const {
    ChallengePhase.finished,
    ChallengePhase.closed,
  }.contains(phase(now));

  /// «Termina en 44 d».
  int daysLeft(DateTime now) =>
      isOver(now) ? 0 : _days(now, end).clamp(0, 1 << 31);

  /// «Empieza en 5 d».
  int daysToStart(DateTime now) => _days(now, start).clamp(0, 1 << 31);

  /// Días para cumplir la meta: los que quedan o, si no ha empezado, todos.
  int daysToGoal(DateTime now) => phase(now) == ChallengePhase.upcoming
      ? _days(start, end) + 1
      : daysLeft(now);

  /// Tiempo transcurrido, de 0 a 1.
  double elapsed(DateTime now) {
    if (isOver(now)) return 1;
    final total = _days(start, end) + 1;
    final gone = now.difference(day(start)).inMinutes / (24 * 60);
    return (gone / total).clamp(0.0, 1.0);
  }

  /// Si participé en algún momento desde [from] (`null`: siempre). Cuenta
  /// desde el día en que me uní hasta el último día o el cierre.
  bool takenPartSince(DateTime? from, DateTime now) {
    final joinedAt = participation?.joinedAt;
    if (joinedAt == null || phase(now) == ChallengePhase.upcoming) return false;
    return from == null || !day(closedAt ?? end).isBefore(day(from));
  }

  /// Si sale con el chip elegido.
  bool matches(ChallengeView? view, DateTime now) => switch (view) {
    null => !isOver(now),
    ChallengeView.mine => joined,
    ChallengeView.available => !joined && !isOver(now),
    ChallengeView.finished => isOver(now),
  };
}
