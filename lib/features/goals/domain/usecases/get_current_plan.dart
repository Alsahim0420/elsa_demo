import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

/// Plan con que entrena hoy la persona (para el aviso de reemplazo).
class GetCurrentPlan extends UseCase<CurrentPlan?, NoParams> {
  const GetCurrentPlan(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<CurrentPlan?>> call(NoParams params) =>
      _repository.getCurrentPlan();
}
