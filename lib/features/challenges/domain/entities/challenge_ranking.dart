import '../../../../core/domain/person_ref.dart';
import '../../../clubs/domain/entities/club.dart';

/// Lo que se compara para ordenar a una persona.
class RankingScore {
  const RankingScore({
    required this.score,
    this.reachedAt,
    this.lastAt,
    this.person,
    this.isMe = false,
  });

  final double score;

  /// Cuándo cumplió la meta.
  final DateTime? reachedAt;

  /// Cuándo llegó a [score].
  final DateTime? lastAt;

  /// `null`: oculta su nombre («Deportista», RET-009).
  final PersonRef? person;
  final bool isMe;
}

/// Fila del ranking, con su puesto.
class RankingRow {
  const RankingRow({
    required this.position,
    required this.score,
    this.person,
    this.isMe = false,
  });

  final int position;
  final double score;
  final PersonRef? person;
  final bool isMe;
}

/// Una página del ranking y mi fila.
class ChallengeRankingPage {
  const ChallengeRankingPage({
    this.rows = const [],
    this.nextCursor,
    this.mine,
    this.limited = false,
  });

  final List<RankingRow> rows;
  final String? nextCursor;

  /// Mi puesto, aunque no salga en [rows]; `null` si no participo.
  final RankingRow? mine;

  /// El plan Free solo deja ver los primeros.
  final bool limited;
}

/// Club inscrito en un reto, con lo que suman sus miembros.
class ClubStandingRow {
  const ClubStandingRow({
    required this.position,
    required this.club,
    required this.score,
  });

  final int position;
  final ClubRef club;
  final double score;
}
