import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

/// Objetivo al que la persona está unida; `null` si todavía no tiene.
class GetActiveGoal extends UseCase<ActiveGoal?, NoParams> {
  const GetActiveGoal(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<ActiveGoal?>> call(NoParams params) =>
      _repository.getActiveGoal();
}
