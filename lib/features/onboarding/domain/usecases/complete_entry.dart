import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/onboarding_progress.dart';
import '../repositories/onboarding_repository.dart';

/// Marca hecha la pantalla de dispositivo («Continuar» o «Después»).
class CompleteEntry extends UseCase<OnboardingProgress, NoParams> {
  const CompleteEntry(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Result<OnboardingProgress>> call(NoParams params) =>
      _repository.completeEntry();
}
