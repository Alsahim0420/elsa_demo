import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/race_plan.dart';
import '../repositories/goals_repository.dart';

/// «Regenerar mi plan» (gasta una de las regeneraciones).
class RegenerateRacePlan extends UseCase<RacePlan, String> {
  const RegenerateRacePlan(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<RacePlan>> call(String params) =>
      _repository.regenerateRacePlan(params);
}
