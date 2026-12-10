import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/getting_started.dart';
import '../entities/onboarding_progress.dart';
import '../repositories/onboarding_repository.dart';

/// Guarda cómo se ve la tarjeta «Primeros pasos» (vista, cerrada).
class UpdateGettingStarted
    extends UseCase<OnboardingProgress, GettingStartedPrefs> {
  const UpdateGettingStarted(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Result<OnboardingProgress>> call(GettingStartedPrefs prefs) =>
      _repository.updateGettingStarted(prefs);
}
