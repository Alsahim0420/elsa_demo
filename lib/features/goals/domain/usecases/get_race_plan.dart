import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/race_plan.dart';
import '../repositories/goals_repository.dart';

/// Plan de carrera de un objetivo.
class GetRacePlan extends UseCase<RacePlan, String> {
  const GetRacePlan(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<RacePlan>> call(String params) =>
      _repository.getRacePlan(params);
}
