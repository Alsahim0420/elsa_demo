import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../domain/entities/challenge.dart';
import '../../domain/entities/challenge_ranking.dart';
import '../../domain/services/challenge_period.dart';
import '../../domain/validators/challenge_validators.dart';

ImageProvider? challengeImage(Challenge c) =>
    c.imageUrl == null ? null : NetworkImage(c.imageUrl!);

String challengeSportLabel(AppStrings s, GoalSport sport) =>
    s.clubSport(running: sport == GoalSport.running);

String challengeMetricLabel(AppStrings s, ChallengeMetric m) => switch (m) {
  ChallengeMetric.time => s.clubTime,
  ChallengeMetric.distance => s.clubDistance,
  ChallengeMetric.elevation => s.clubElevation,
  ChallengeMetric.outings => s.challengeOutingsType,
};

/// Lo que se puede elegir al crear (CLUB-031: sin salidas).
Map<ChallengeMetric, String> challengeFormMetrics(AppStrings s) => {
  for (final m in ChallengeMetric.values)
    if (m != ChallengeMetric.outings) m: challengeMetricLabel(s, m),
};

/// «16.000 km», «40 h» o «5 salidas».
String challengeAmount(AppStrings s, Challenge c, int value) =>
    _amount(s, c.goal.metric, value);

String _amount(AppStrings s, ChallengeMetric m, int value) =>
    m == ChallengeMetric.outings
    ? s.challengeOutings(value)
    : s.clubAmount(
        value,
        hours: m == ChallengeMetric.time,
        meters: m == ChallengeMetric.elevation,
      );

/// «5 salidas de 80 km o más», «Rodar 16.000 km» o «150.000 m de desnivel».
String challengeName(AppStrings s, Challenge c) => switch (c.goal.metric) {
  ChallengeMetric.outings => s.challengeOutingsName(
    c.goal.amount,
    c.goal.minKm ?? 0,
  ),
  ChallengeMetric.elevation => s.challengeElevationName(
    challengeAmount(s, c, c.goal.amount),
  ),
  _ => s.clubChallengeName(
    challengeAmount(s, c, c.goal.amount),
    running: c.sport == GoalSport.running,
  ),
};

/// «342 km», en la unidad del ranking.
String challengeScore(AppStrings s, Challenge c, double score) =>
    '${s.challengeValue(score)} ${switch (c.goal.scoreMetric) {
      ChallengeMetric.time => 'h',
      ChallengeMetric.elevation => 'm',
      _ => 'km',
    }}';

/// «0 de 5» o «62 de 100 km».
String challengeProgressLabel(AppStrings s, Challenge c) =>
    s.challengeProgressOf(
      c.progress.value,
      c.goal.metric == ChallengeMetric.outings
          ? '${c.goal.amount}'
          : challengeAmount(s, c, c.goal.amount),
    );

/// «Termina en 44 d», «Finalizado»… Penpot solo trae esos dos.
String challengeStatus(AppStrings s, Challenge c, DateTime now) =>
    switch (c.phase(now)) {
      ChallengePhase.upcoming => s.challengeStartsIn(c.daysToStart(now)),
      ChallengePhase.running =>
        c.isFull && !c.joined
            ? s.challengeFullBadge
            : s.challengeEndsIn(c.daysLeft(now)),
      ChallengePhase.finished => s.challengeFinishedBadge,
      ChallengePhase.closed => s.challengeClosedBadge,
    };

/// Segunda línea de la tarjeta (RET-007). El club, si es de uno, va junto a
/// las fechas (propuesto).
String challengeCardDetail(AppStrings s, Challenge c, DateTime now) => [
  [s.clubDateRange(c.start, c.end), ?c.club?.name].join(' · '),
  [s.challengePeople(c.participants), challengeStatus(s, c, now)].join(' · '),
].join('\n');

String rankingName(AppStrings s, RankingRow r) {
  final name = r.person?.name ?? s.challengeAnonymous;
  return r.isMe ? s.challengeMe(name) : name;
}

String? challengeFieldError(AppStrings s, ChallengeFieldError? e) =>
    switch (e) {
      null => null,
      ChallengeFieldError.empty => s.validationRequired,
      ChallengeFieldError.tooLong => s.tooLong(
        ChallengeValidators.maxDescription,
      ),
      ChallengeFieldError.invalidDate => s.clubInvalidDate,
      ChallengeFieldError.pastDate => s.clubPastDate,
      ChallengeFieldError.endBeforeStart => s.clubEndBeforeStart,
      ChallengeFieldError.invalidNumber => s.clubInvalidGoal,
      ChallengeFieldError.startLocked => s.challengeStartLocked,
      ChallengeFieldError.endShortened => s.challengeEndShortened,
    };
