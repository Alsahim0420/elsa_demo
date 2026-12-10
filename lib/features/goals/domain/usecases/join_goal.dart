import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

/// «Unirse al Objetivo»: reemplaza el plan actual.
class JoinGoal extends UseCase<Goal, String> {
  const JoinGoal(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<Goal>> call(String params) => _repository.joinGoal(params);
}
