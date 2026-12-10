import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/own_race.dart';
import '../repositories/goals_repository.dart';

/// Guarda «Mi propia carrera» como evento en la semana.
class SaveOwnRace extends UseCase<SavedRace, OwnRace> {
  const SaveOwnRace(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<SavedRace>> call(OwnRace params) =>
      _repository.saveOwnRace(params);
}
