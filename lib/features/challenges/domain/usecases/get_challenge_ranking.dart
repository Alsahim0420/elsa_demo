import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/subscription.dart';
import '../../../goals/domain/usecases/get_subscription_tier.dart';
import '../entities/challenge_ranking.dart';
import '../repositories/challenges_repository.dart';

class RankingQuery {
  const RankingQuery(this.challengeId, {this.cursor});
  final String challengeId;
  final String? cursor;
}

/// Ranking por páginas. Con el plan Free, solo los 10 primeros y mi puesto
/// (RET-009, fila 8).
class GetChallengeRanking extends UseCase<ChallengeRankingPage, RankingQuery> {
  const GetChallengeRanking(this._repository, this._getTier);
  final ChallengesRepository _repository;
  final GetSubscriptionTier _getTier;

  static const freeRows = 10;

  @override
  Future<Result<ChallengeRankingPage>> call(RankingQuery params) async {
    final r = await _repository.getRanking(
      params.challengeId,
      cursor: params.cursor,
    );
    if (r case Ok(value: final page)) {
      final premium = switch (await _getTier(const NoParams())) {
        Ok(value: SubscriptionTier.premium) => true,
        _ => false,
      };
      final more = page.rows.length > freeRows || page.nextCursor != null;
      if (!premium && more) {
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
