import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/domain/usecases/billing_usecases.dart';
import '../entities/challenge_ranking.dart';
import '../repositories/challenges_repository.dart';

class RankingQuery {
  const RankingQuery(this.challengeId, {this.cursor});
  final String challengeId;
  final String? cursor;
}

/// Ranking por páginas. En Freemium, solo los 10 primeros y mi puesto
/// (RET-009, fila 8); el ranking completo es de Pro ([ProFeature.fullRanking]).
class GetChallengeRanking extends UseCase<ChallengeRankingPage, RankingQuery> {
  const GetChallengeRanking(this._repository, this._has);
  final ChallengesRepository _repository;
  final HasEntitlement _has;

  static const freeRows = 10;

  @override
  Future<Result<ChallengeRankingPage>> call(RankingQuery params) async {
    final r = await _repository.getRanking(
      params.challengeId,
      cursor: params.cursor,
    );
    if (r case Ok(value: final page)) {
      final full = _has(ProFeature.fullRanking);
      final more = page.rows.length > freeRows || page.nextCursor != null;
      if (!full && more) {
        return Ok(
          ChallengeRankingPage(
            rows: [...page.rows.take(freeRows)],
            mine: page.mine,
            limited: true,
          ),
        );
      }
    }
    return r;
  }
}
