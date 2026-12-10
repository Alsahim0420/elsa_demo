import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/race_plan.dart';
import '../repositories/goals_repository.dart';

class ChangeRaceDateParams {
  const ChangeRaceDateParams(this.goalId, this.date);
  final String goalId;
  final DateTime date;
}

/// «Guardar fecha»: cambia la fecha de la carrera y recalcula el plan.
class ChangeRaceDate extends UseCase<RacePlan, ChangeRaceDateParams> {
  const ChangeRaceDate(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<RacePlan>> call(ChangeRaceDateParams params) =>
      _repository.changeRaceDate(params.goalId, params.date);
}
