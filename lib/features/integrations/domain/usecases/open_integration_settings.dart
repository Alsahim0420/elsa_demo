import '../repositories/integrations_repository.dart';

/// «Reconectar» con el permiso negado: abre los ajustes del sistema.
class OpenIntegrationSettings {
  const OpenIntegrationSettings(this._repository);
  final IntegrationsRepository _repository;

  Future<void> call() => _repository.openPermissionSettings();
}
