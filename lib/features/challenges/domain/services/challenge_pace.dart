import '../../../goals/domain/entities/goal.dart';
import '../entities/challenge.dart';
import 'challenge_period.dart';

/// «Ritmo y señal» (RET-012 y 013): lo que hace falta para llegar a la meta
/// con los días que quedan.
class ChallengePace {
  const ChallengePace._({this.everyDays, this.perDay, required this.demanding});

  /// «Necesitas 1 cada 9 días» (salidas).
  final int? everyDays;

  /// «Necesitas ~364 km por día», en la unidad de la meta.
  final int? perDay;

  /// Penpot no define el límite. Propuesto: más de 100 km al día en bici o
  /// 20 corriendo, 2.000 m de desnivel, 4 horas o una salida al día.
  final bool demanding;

  static int _limit(Challenge c) => switch (c.goal.metric) {
    ChallengeMetric.distance => c.sport == GoalSport.cycling ? 100 : 20,
    ChallengeMetric.elevation => 2000,
    ChallengeMetric.time => 4,
    ChallengeMetric.outings => 1,
  };

  /// `null` si ya se cumplió o el reto terminó.
  static ChallengePace? of(Challenge c, DateTime now) {
    final missing = c.goal.amount - c.progress.value;
    if (c.isOver(now) || missing <= 0) return null;
    // El último día también sirve.
    final days = c.daysToGoal(now) < 1 ? 1 : c.daysToGoal(now);
    final demanding = missing / days > _limit(c);
    if (c.goal.metric == ChallengeMetric.outings && !demanding) {
      return ChallengePace._(
        everyDays: (days / missing).round(),
        demanding: false,
      );
    }
    final perDay = (missing / days).round();
    return ChallengePace._(
      perDay: perDay < 1 ? 1 : perDay,
      demanding: demanding,
    );
  }
}
