import '../../../../core/error/result.dart';
import '../entities/integration_connection.dart';
import '../entities/integration_provider.dart';
import '../entities/synced_activity.dart';

/// Conexiones con relojes, apps y salud. Todo cambio de estado se publica
/// en [connectionChanges] (también los pasos intermedios: conectando,
/// sincronizando).
abstract interface class IntegrationsRepository {
  Stream<List<IntegrationConnection>> get connectionChanges;

  /// Cada actividad nueva que trae una sincronización.
  Stream<SyncedActivity> get newActivities;

  /// Las que se ofrecen en esta plataforma (Apple Health solo en iOS).
  Future<Result<List<IntegrationConnection>>> getConnections();

  /// Autoriza la cuenta (OAuth) o pide el permiso de salud y liga la
  /// integración. No sincroniza.
  Future<Result<IntegrationConnection>> connect(IntegrationProvider provider);

  Future<Result<IntegrationConnection>> disconnect(
    IntegrationProvider provider,
  );

  /// Trae las actividades nuevas. Si falla, la integración queda en error.
  Future<Result<List<SyncedActivity>>> sync(IntegrationProvider provider);

  /// Abre los ajustes del sistema para dar un permiso negado.
  Future<void> openPermissionSettings();
}
