import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/training.dart';
import '../repositories/onboarding_repository.dart';

/// Crea el plan con las respuestas del asistente.
class CreateTrainingPlan extends UseCase<TrainingPlanSummary, TrainingDraft> {
  const CreateTrainingPlan(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Result<TrainingPlanSummary>> call(TrainingDraft draft) =>
      _repository.createPlan(draft);
}
