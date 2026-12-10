import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

/// «Crear y elegir»: crea el objetivo y la persona lo elige.
class CreateGoal extends UseCase<Goal, NewGoal> {
  const CreateGoal(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<Goal>> call(NewGoal params) => _repository.createGoal(
    NewGoal(
      name: params.name.trim(),
      date: params.date,
      distanceKm: params.distanceKm,
      city: params.city.trim(),
      sport: params.sport,
      route: params.route,
    ),
  );
}
