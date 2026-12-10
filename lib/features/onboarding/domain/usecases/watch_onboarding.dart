import '../entities/onboarding_progress.dart';
import '../repositories/onboarding_repository.dart';

/// Cambios del progreso y su valor actual.
class WatchOnboarding {
  const WatchOnboarding(this._repository);
  final OnboardingRepository _repository;

  Stream<OnboardingProgress?> call() => _repository.progressChanges;

  OnboardingProgress? get current => _repository.current;
}
