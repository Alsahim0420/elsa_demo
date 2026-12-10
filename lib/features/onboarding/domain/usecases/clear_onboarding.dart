import '../repositories/onboarding_repository.dart';

/// Olvida el progreso en memoria (al salir de la cuenta).
class ClearOnboarding {
  const ClearOnboarding(this._repository);
  final OnboardingRepository _repository;

  void call() => _repository.clear();
}
