import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/training.dart';
import '../repositories/onboarding_repository.dart';

class ListTrainingGoalsParams {
  const ListTrainingGoalsParams(this.sport, this.intent);
  final Sport sport;
  final TrainingIntent intent;
}

/// Objetivos del catálogo para un deporte e intención.
class ListTrainingGoals
    extends UseCase<List<TrainingGoal>, ListTrainingGoalsParams> {
  const ListTrainingGoals(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Result<List<TrainingGoal>>> call(ListTrainingGoalsParams params) =>
      _repository.listGoals(params.sport, params.intent);
}
