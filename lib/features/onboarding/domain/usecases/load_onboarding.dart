import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/onboarding_progress.dart';
import '../repositories/onboarding_repository.dart';

/// Carga el progreso de la persona (por su id).
class LoadOnboarding extends UseCase<OnboardingProgress, String> {
  const LoadOnboarding(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Result<OnboardingProgress>> call(String userId) =>
      _repository.load(userId);
}
