part of 'challenge_ranking_bloc.dart';

enum ChallengeRankingStatus { loading, ready, failure }

final class ChallengeRankingState {
  const ChallengeRankingState({
    this.status = ChallengeRankingStatus.loading,
    this.challengeId = '',
    this.rows = const [],
    this.cursor,
    this.mine,
    this.limited = false,
    this.more = ClubMore.idle,
  });

  final ChallengeRankingStatus status;
  final String challengeId;
  final List<RankingRow> rows;
  final String? cursor;
  final RankingRow? mine;

  /// El plan Free solo deja ver los primeros.
  final bool limited;
  final ClubMore more;

  /// Mi puesto va aparte si aún no sale en la lista.
  RankingRow? get mineBelow =>
      mine == null || rows.any((r) => r.isMe) ? null : mine;

  ChallengeRankingState copyWith({
    ChallengeRankingStatus? status,
    List<RankingRow>? rows,
    String? Function()? cursor,
    RankingRow? Function()? mine,
    bool? limited,
    ClubMore? more,
  }) => ChallengeRankingState(
    status: status ?? this.status,
    challengeId: challengeId,
    rows: rows ?? this.rows,
    cursor: cursor != null ? cursor() : this.cursor,
    mine: mine != null ? mine() : this.mine,
    limited: limited ?? this.limited,
    more: more ?? this.more,
  );
}
