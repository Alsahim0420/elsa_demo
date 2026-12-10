import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/goals_repository.dart';

/// Peso de los datos básicos, para «Tus datos» del plan de carrera.
class GetAthleteWeight extends UseCase<double?, NoParams> {
  const GetAthleteWeight(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<double?>> call(NoParams params) =>
      _repository.getAthleteWeight();
}
