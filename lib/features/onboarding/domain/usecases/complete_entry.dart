import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/onboarding_progress.dart';
import '../repositories/onboarding_repository.dart';

/// Cierra las páginas de primeros pasos en esta apertura de la app
/// («Continuar» o «Después» en la última página).
class CompleteEntry extends UseCase<OnboardingProgress, NoParams> {
  const CompleteEntry(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Result<OnboardingProgress>> call(NoParams params) =>
      _repository.completeEntry();
}
