import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/integration.dart';
import '../entities/onboarding_progress.dart';
import '../repositories/onboarding_repository.dart';

class SetIntegrationParams {
  const SetIntegrationParams(this.integration, {required this.connected});
  final Integration integration;
  final bool connected;
}

/// Conecta o desconecta una integración (Apple Health pide permiso).
class SetIntegration extends UseCase<OnboardingProgress, SetIntegrationParams> {
  const SetIntegration(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Result<OnboardingProgress>> call(SetIntegrationParams params) =>
      _repository.setIntegration(
        params.integration,
        connected: params.connected,
      );
}
