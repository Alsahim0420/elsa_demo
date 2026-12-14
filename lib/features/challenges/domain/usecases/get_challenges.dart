import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/challenge_query.dart';
import '../repositories/challenges_repository.dart';

class ChallengesQuery {
  const ChallengesQuery(this.filter, {this.cursor});
  final ChallengeFilter filter;
  final String? cursor;
}

/// Lista de retos con filtros y orden (RET-007 y 008).
class GetChallenges extends UseCase<ChallengePage, ChallengesQuery> {
  const GetChallenges(this._repository);
  final ChallengesRepository _repository;

  @override
  Future<Result<ChallengePage>> call(ChallengesQuery params) =>
      _repository.getChallenges(params.filter, cursor: params.cursor);
}
