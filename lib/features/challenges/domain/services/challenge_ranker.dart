import '../entities/challenge_ranking.dart';

/// Orden del ranking.
///
/// Más acumulado, primero. Empate (RET-011): quien llegó antes a la meta.
/// Propuesto: si nadie llegó, quien alcanzó antes ese valor; y si sigue el
/// empate, comparten puesto (1, 2, 2, 4).
abstract final class ChallengeRanker {
  static int compare(RankingScore a, RankingScore b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    final byGoal = _earlier(a.reachedAt, b.reachedAt);
    if (byGoal != 0) return byGoal;
    return _earlier(a.lastAt, b.lastAt);
  }

  /// Quien no tiene fecha va después.
  static int _earlier(DateTime? a, DateTime? b) => switch ((a, b)) {
    (null, null) => 0,
    (null, _) => 1,
    (_, null) => -1,
    (final x?, final y?) => x.compareTo(y),
  };

  static List<RankingRow> rank(Iterable<RankingScore> all) {
    // Quienes empatan quedan en el orden en que llegaron (sort no lo
    // asegura).
    final sorted = all.indexed.toList()
      ..sort((a, b) {
        final c = compare(a.$2, b.$2);
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    final rows = <RankingRow>[];
    for (final (i, (_, s)) in sorted.indexed) {
      final tied = i > 0 && compare(sorted[i - 1].$2, s) == 0;
      rows.add(
        RankingRow(
          position: tied ? rows[i - 1].position : i + 1,
          score: s.score,
          person: s.person,
          isMe: s.isMe,
        ),
      );
    }
    return rows;
  }
}
