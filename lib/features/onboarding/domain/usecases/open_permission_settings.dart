import '../repositories/onboarding_repository.dart';

/// Abre los ajustes del sistema para dar un permiso negado.
class OpenPermissionSettings {
  const OpenPermissionSettings(this._repository);
  final OnboardingRepository _repository;

  Future<void> call() => _repository.openPermissionSettings();
}
