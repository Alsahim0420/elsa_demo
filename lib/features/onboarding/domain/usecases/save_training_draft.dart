import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/onboarding_progress.dart';
import '../entities/training.dart';
import '../repositories/onboarding_repository.dart';

/// Guarda el borrador del asistente para retomarlo.
class SaveTrainingDraft extends UseCase<OnboardingProgress, TrainingDraft> {
  const SaveTrainingDraft(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Result<OnboardingProgress>> call(TrainingDraft draft) =>
      _repository.saveDraft(draft);
}
