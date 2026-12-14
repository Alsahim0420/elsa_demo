import '../entities/challenge.dart';
import '../entities/challenge_activity.dart';
import 'challenge_period.dart';

/// Qué actividades cuentan y cuánto suman. Es la misma regla que aplica el
/// backend (docs/arquitectura.md · «Retos»).
///
/// De Penpot (RET-011): el deporte del reto, las actividades desde el día en
/// que la persona se une y 1 punto por kilómetro. Propuesto: los límites del
/// periodo, el mínimo de las salidas y no contar dos veces.
abstract final class ChallengeScoring {
  /// Si [a] cuenta para quien se unió en [joinedAt].
  static bool counts(Challenge c, DateTime joinedAt, ChallengeActivity a) {
    final day = ChallengePeriod.day(a.startedAt);
    final from = joinedAt.isAfter(c.start) ? joinedAt : c.start;
    if (day.isBefore(ChallengePeriod.day(from)) ||
        day.isAfter(ChallengePeriod.day(c.end)) ||
        (c.closedAt != null && a.startedAt.isAfter(c.closedAt!))) {
      return false;
    }
    if (a.sport != c.sport || (a.indoor && !c.indoorCounts)) return false;
    if (c.goal.metric == ChallengeMetric.outings) {
      return a.distanceKm >= (c.goal.minKm ?? 0);
    }
    return amount(c.goal.metric, a) > 0;
  }

  /// Lo que suma [a] en la unidad de [metric].
  static double amount(ChallengeMetric metric, ChallengeActivity a) =>
      switch (metric) {
        ChallengeMetric.time => a.minutes / 60,
        ChallengeMetric.distance => a.distanceKm,
        ChallengeMetric.elevation => a.elevationM.toDouble(),
        ChallengeMetric.outings => 1,
      };

  /// Sin repetidas. La misma salida puede llegar de dos dispositivos (Garmin
  /// y Strava): si se cruzan en el tiempo, vale la más larga. Una sesión
  /// marcada a mano no cuenta si una actividad sincronizada del mismo deporte
  /// y día ya la cubre: cada actividad cubre una sola sesión.
  static List<ChallengeActivity> unique(Iterable<ChallengeActivity> all) {
    final byId = {for (final a in all) a.id: a};
    final synced = <ChallengeActivity>[];
    for (final a in [
      ...byId.values.where((a) => !a.isManual),
    ]..sort((a, b) => b.distanceKm.compareTo(a.distanceKm))) {
      final repeated = synced.any(
        (x) =>
            x.sport == a.sport &&
            x.startedAt.isBefore(a.finishedAt) &&
            a.startedAt.isBefore(x.finishedAt),
      );
      if (!repeated) synced.add(a);
    }
    final free = [...synced];
    final manual = <ChallengeActivity>[];
    for (final m in byId.values.where((a) => a.isManual)) {
      final i = free.indexWhere(
        (a) =>
            a.sport == m.sport &&
            ChallengePeriod.day(a.startedAt) ==
                ChallengePeriod.day(m.startedAt),
      );
      i < 0 ? manual.add(m) : free.removeAt(i);
    }
    return [...synced, ...manual]
      ..sort((a, b) => a.finishedAt.compareTo(b.finishedAt));
  }

  /// Lo acumulado con [activities], a partir de [from].
  static ChallengeProgress progress(
    Challenge c,
    DateTime joinedAt,
    Iterable<ChallengeActivity> activities, {
    ChallengeProgress from = const ChallengeProgress(),
  }) {
    var value = from.value;
    var score = from.score;
    var reachedAt = from.reachedAt;
    for (final a in unique(activities)) {
      if (!counts(c, joinedAt, a)) continue;
      value += amount(c.goal.metric, a);
      score += amount(c.goal.scoreMetric, a);
      if (value >= c.goal.amount) reachedAt ??= a.finishedAt;
    }
    return ChallengeProgress(value: value, score: score, reachedAt: reachedAt);
  }
}
