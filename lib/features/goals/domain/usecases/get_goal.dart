import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

/// Detalle de un objetivo.
class GetGoal extends UseCase<Goal, String> {
  const GetGoal(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<Goal>> call(String params) => _repository.getGoal(params);
}
