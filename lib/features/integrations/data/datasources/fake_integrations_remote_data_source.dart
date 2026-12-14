import '../../../goals/domain/entities/goal.dart';
import '../../domain/entities/integration_connection.dart';
import '../../domain/entities/integration_provider.dart';
import '../models/integration_models.dart';
import 'integration_exception.dart';
import 'integrations_remote_data_source.dart';

/// Servidor simulado de integraciones, con los estados de ACT-003:
///
/// - Por defecto ([initial]): Strava conectado (última sincronización hoy,
///   6:12 a. m.), Garmin con reconexión necesaria, Polar con error y el
///   resto desconectado.
/// - [linkedElsewhere]: proveedores cuya cuenta ya está en otro perfil
///   (ACT-004 · «Cuenta ligada a otro perfil»).
/// - [failSync]: proveedores cuya sincronización falla (queda en error).
/// - La primera sincronización de cada proveedor trae una salida en bici de
///   hoy y un rodaje de hace dos días; las siguientes no traen nada nuevo.
class FakeIntegrationsRemoteDataSource implements IntegrationsRemoteDataSource {
  FakeIntegrationsRemoteDataSource({
    this.latency = const Duration(milliseconds: 500),
    Map<IntegrationProvider, IntegrationStatus>? initial,
    Set<IntegrationProvider>? linkedElsewhere,
    Set<IntegrationProvider>? failSync,
    this.failLoads = false,
    DateTime Function()? now,
  }) : linkedElsewhere = linkedElsewhere ?? {},
       failSync = failSync ?? {},
       _now = now ?? DateTime.now {
    final n = _now();
    final start = initial ?? defaultStatuses;
    _connections = {
      for (final p in IntegrationProvider.values)
        p: IntegrationConnectionModel(
          provider: p,
          status: start[p] ?? IntegrationStatus.disconnected,
          lastSyncAt: start[p] == IntegrationStatus.connected
              ? DateTime(n.year, n.month, n.day, 6, 12)
              : null,
        ),
    };
    _synced = {
      for (final e in start.entries)
        if (e.value == IntegrationStatus.connected) e.key,
    };
  }

  static const defaultStatuses = {
    IntegrationProvider.strava: IntegrationStatus.connected,
    IntegrationProvider.garmin: IntegrationStatus.reconnectRequired,
    IntegrationProvider.polar: IntegrationStatus.error,
  };

  /// Todos desconectados (ACT-003 · Desconectado).
  static const allDisconnected = <IntegrationProvider, IntegrationStatus>{};

  final Duration latency;
  final Set<IntegrationProvider> linkedElsewhere;
  final Set<IntegrationProvider> failSync;
  bool failLoads;
  final DateTime Function() _now;

  late final Map<IntegrationProvider, IntegrationConnectionModel> _connections;

  /// Proveedores que ya trajeron su historial.
  late final Set<IntegrationProvider> _synced;

  Future<void> _wait() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
  }

  IntegrationConnectionModel _set(
    IntegrationProvider p,
    IntegrationConnectionModel Function(IntegrationConnectionModel) f,
  ) => _connections[p] = f(_connections[p]!);

  @override
  Future<List<IntegrationConnectionModel>> fetchConnections() async {
    await _wait();
    if (failLoads) {
      throw const IntegrationException(IntegrationException.network);
    }
    return [for (final p in IntegrationProvider.values) _connections[p]!];
  }

  @override
  Future<IntegrationConnectionModel> link(
    IntegrationProvider provider, {
    String? authCode,
  }) async {
    await _wait();
    if (linkedElsewhere.contains(provider)) {
      throw const IntegrationException(IntegrationException.linkedElsewhere);
    }
    return _set(
      provider,
      (c) => c.copyWith(status: IntegrationStatus.connected),
    );
  }

  @override
  Future<IntegrationConnectionModel> unlink(
    IntegrationProvider provider,
  ) async {
    await _wait();
    _synced.remove(provider);
    return _set(
      provider,
      (c) => c.copyWith(
        status: IntegrationStatus.disconnected,
        lastSyncAt: () => null,
      ),
    );
  }

  @override
  Future<IntegrationConnectionModel> markPermissionDenied(
    IntegrationProvider provider,
  ) async {
    await _wait();
    return _set(
      provider,
      (c) => c.copyWith(status: IntegrationStatus.permissionDenied),
    );
  }

  List<SyncedActivityModel> _history(IntegrationProvider p) {
    if (!_synced.add(p)) return const [];
    final n = _now();
    final today = DateTime(n.year, n.month, n.day);
    return [
      SyncedActivityModel(
        id: '${p.name}-1',
        provider: p,
        sport: GoalSport.cycling,
        startedAt: today.add(const Duration(hours: 6)),
        minutes: 62,
        distanceKm: 27.4,
        elevationM: 310,
      ),
      SyncedActivityModel(
        id: '${p.name}-2',
        provider: p,
        sport: GoalSport.running,
        startedAt: today.subtract(const Duration(days: 2, hours: -7)),
        minutes: 48,
        distanceKm: 8.1,
      ),
    ];
  }

  SyncResponseModel _done(
    IntegrationProvider p,
    List<SyncedActivityModel> activities,
  ) {
    if (failSync.contains(p)) {
      _set(p, (c) => c.copyWith(status: IntegrationStatus.error));
      throw const IntegrationException(IntegrationException.syncFailed);
    }
    final connection = _set(
      p,
      (c) => c.copyWith(status: IntegrationStatus.connected, lastSyncAt: _now),
    );
    return SyncResponseModel(connection: connection, activities: activities);
  }

  @override
  Future<SyncResponseModel> sync(IntegrationProvider provider) async {
    await _wait();
    return _done(
      provider,
      failSync.contains(provider) ? const [] : _history(provider),
    );
  }

  @override
  Future<SyncResponseModel> uploadHealth(
    IntegrationProvider provider,
    List<SyncedActivityModel> activities,
  ) async {
    await _wait();
    return _done(provider, activities);
  }
}
