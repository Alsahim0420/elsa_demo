import 'dart:async';

import '../../../../core/error/result.dart';
import '../../domain/entities/integration_connection.dart';
import '../../domain/entities/integration_failure.dart';
import '../../domain/entities/integration_provider.dart';
import '../../domain/entities/synced_activity.dart';
import '../../domain/repositories/integrations_repository.dart';
import '../datasources/health_data_source.dart';
import '../datasources/integration_exception.dart';
import '../datasources/integrations_remote_data_source.dart';
import '../datasources/provider_auth_data_source.dart';
import '../models/integration_models.dart';

class IntegrationsRepositoryImpl implements IntegrationsRepository {
  IntegrationsRepositoryImpl({
    required this._remote,
    required this._auth,
    required this._health,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final IntegrationsRemoteDataSource _remote;
  final ProviderAuthDataSource _auth;
  final HealthDataSource _health;
  final DateTime Function() _now;

  final _changes = StreamController<List<IntegrationConnection>>.broadcast();
  final _activities = StreamController<SyncedActivity>.broadcast();
  final Map<IntegrationProvider, IntegrationConnection> _cache = {};

  /// Lo primero que se lee de salud: los últimos 30 días.
  static const healthHistory = Duration(days: 30);

  @override
  Stream<List<IntegrationConnection>> get connectionChanges => _changes.stream;

  @override
  Stream<SyncedActivity> get newActivities => _activities.stream;

  bool _offered(IntegrationProvider p) => !p.isHealth || _health.isAvailable;

  List<IntegrationConnection> get _list => [
    for (final p in IntegrationProvider.values)
      if (_offered(p) && _cache[p] != null) _cache[p]!,
  ];

  IntegrationConnection _put(IntegrationConnection c) {
    _cache[c.provider] = c;
    _changes.add(_list);
    return c;
  }

  IntegrationConnection _current(IntegrationProvider p) =>
      _cache[p] ?? IntegrationConnection(provider: p);

  IntegrationFailure _failure(Object e, IntegrationFailureType fallback) =>
      IntegrationFailure(switch (e) {
        IntegrationException(code: IntegrationException.cancelled) =>
          IntegrationFailureType.cancelled,
        IntegrationException(code: IntegrationException.linkedElsewhere) =>
          IntegrationFailureType.accountLinkedElsewhere,
        IntegrationException(code: IntegrationException.syncFailed) =>
          IntegrationFailureType.syncFailed,
        IntegrationException() => fallback,
        _ => IntegrationFailureType.unknown,
      });

  @override
  Future<Result<List<IntegrationConnection>>> getConnections() async {
    try {
      for (final m in await _remote.fetchConnections()) {
        _cache[m.provider] = m.toEntity();
      }
      _changes.add(_list);
      return Ok(_list);
    } catch (e) {
      return Err(_failure(e, IntegrationFailureType.loadFailed));
    }
  }

  @override
  Future<Result<IntegrationConnection>> connect(
    IntegrationProvider provider,
  ) async {
    final before = _current(provider);
    _put(before.copyWith(status: IntegrationStatus.connecting));
    try {
      if (provider.isHealth) {
        if (!await _health.requestPermission()) {
          _put((await _remote.markPermissionDenied(provider)).toEntity());
          return const Err(
            IntegrationFailure(IntegrationFailureType.permissionDenied),
          );
        }
        return Ok(_put((await _remote.link(provider)).toEntity()));
      }
      final code = await _auth.authorize(provider);
      return Ok(
        _put((await _remote.link(provider, authCode: code)).toEntity()),
      );
    } catch (e) {
      _put(before);
      return Err(_failure(e, IntegrationFailureType.saveFailed));
    }
  }

  @override
  Future<Result<IntegrationConnection>> disconnect(
    IntegrationProvider provider,
  ) async {
    try {
      return Ok(_put((await _remote.unlink(provider)).toEntity()));
    } catch (e) {
      return Err(_failure(e, IntegrationFailureType.saveFailed));
    }
  }

  @override
  Future<Result<List<SyncedActivity>>> sync(
    IntegrationProvider provider,
  ) async {
    final before = _current(provider);
    _put(before.copyWith(status: IntegrationStatus.syncing));
    try {
      final SyncResponseModel response;
      if (provider.isHealth) {
        final since = before.lastSyncAt ?? _now().subtract(healthHistory);
        final read = await _health.readWorkouts(since);
        response = await _remote.uploadHealth(provider, read);
      } else {
        response = await _remote.sync(provider);
      }
      _put(response.connection.toEntity());
      final activities = [for (final a in response.activities) a.toEntity()];
      activities.forEach(_activities.add);
      return Ok(activities);
    } catch (e) {
      _put(before.copyWith(status: IntegrationStatus.error));
      return Err(_failure(e, IntegrationFailureType.syncFailed));
    }
  }

  @override
  Future<void> openPermissionSettings() => _health.openSettings();
}
