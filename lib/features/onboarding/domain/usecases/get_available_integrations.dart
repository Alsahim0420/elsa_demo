import '../entities/integration.dart';
import '../repositories/onboarding_repository.dart';

/// Integraciones que se ofrecen en esta plataforma.
class GetAvailableIntegrations {
  const GetAvailableIntegrations(this._repository);
  final OnboardingRepository _repository;

  List<Integration> call() => _repository.availableIntegrations;
}
