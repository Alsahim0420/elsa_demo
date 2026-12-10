import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

/// «¿Es alguna de estas?»: objetivos parecidos al nombre escrito.
class FindSimilarGoals extends UseCase<List<Goal>, String> {
  const FindSimilarGoals(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<List<Goal>>> call(String params) =>
      _repository.findSimilarGoals(params.trim());
}
