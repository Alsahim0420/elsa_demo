import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/ranking.dart';
import '../repositories/goals_repository.dart';

class GetGoalRankingParams {
  const GetGoalRankingParams(this.goalId, this.metric);
  final String goalId;
  final RankingMetric metric;
}

/// «Ver ranking»: últimas 4 semanas de los inscritos.
class GetGoalRanking extends UseCase<GoalRanking, GetGoalRankingParams> {
  const GetGoalRanking(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<GoalRanking>> call(GetGoalRankingParams params) =>
      _repository.getRanking(params.goalId, params.metric);
}
