import '../../domain/entities/integration_provider.dart';
import '../models/integration_models.dart';

/// API de ELSA para las integraciones: guarda el estado de cada conexión y,
/// en los proveedores con OAuth, trae las actividades desde el proveedor.
abstract interface class IntegrationsRemoteDataSource {
  Future<List<IntegrationConnectionModel>> fetchConnections();

  /// Liga el proveedor con el código de la vuelta de OAuth ([authCode]) o,
  /// en salud, sin código. Lanza `linked_elsewhere` si la cuenta ya está en
  /// otro perfil.
  Future<IntegrationConnectionModel> link(
    IntegrationProvider provider, {
    String? authCode,
  });

  Future<IntegrationConnectionModel> unlink(IntegrationProvider provider);

  /// Guarda que se negó el permiso del sistema.
  Future<IntegrationConnectionModel> markPermissionDenied(
    IntegrationProvider provider,
  );

  /// Trae del proveedor las actividades nuevas. Si falla, la conexión queda
  /// en error y lanza `sync_failed`.
  Future<SyncResponseModel> sync(IntegrationProvider provider);

  /// Sube lo leído de salud en el equipo.
  Future<SyncResponseModel> uploadHealth(
    IntegrationProvider provider,
    List<SyncedActivityModel> activities,
  );
}
