import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/integration_connection.dart';
import '../../../domain/entities/integration_failure.dart';
import '../../../domain/entities/integration_provider.dart';
import '../../../domain/usecases/connect_integration.dart';
import '../../../domain/usecases/disconnect_integration.dart';
import '../../../domain/usecases/get_connections.dart';
import '../../../domain/usecases/open_integration_settings.dart';
import '../../../domain/usecases/sync_integration.dart';
import '../../../domain/usecases/watch_connections.dart';

part 'devices_event.dart';
part 'devices_state.dart';

/// Dispositivos (ACT-003): un ítem por proveedor con su estado. Los estados
/// de paso («Conectando», «Sincronizando») llegan por [WatchConnections].
class DevicesBloc extends Bloc<DevicesEvent, DevicesState> {
  DevicesBloc({
    required this._getConnections,
    required this._connect,
    required this._disconnect,
    required this._sync,
    required this._openSettings,
    required WatchConnections watchConnections,
  }) : super(const DevicesState()) {
    on<DevicesStarted>(_onStarted);
    on<DevicesRetried>(_onStarted);
    on<_DevicesConnectionsChanged>(
      (e, emit) => emit(
        state.copyWith(connections: e.connections, status: DevicesStatus.ready),
      ),
    );
    on<DevicesConnectRequested>(_onConnect);
    on<DevicesSyncRequested>(_onSync);
    on<DevicesDisconnectConfirmed>(_onDisconnect);
    on<DevicesSettingsRequested>(_onSettings);
    _changes = watchConnections().listen(
      (c) => add(_DevicesConnectionsChanged(c)),
    );
  }

  final GetConnections _getConnections;
  final ConnectIntegration _connect;
  final DisconnectIntegration _disconnect;
  final SyncIntegration _sync;
  final OpenIntegrationSettings _openSettings;
  late final StreamSubscription<List<IntegrationConnection>> _changes;

  Future<void> _onStarted(DevicesEvent e, Emitter<DevicesState> emit) async {
    emit(state.copyWith(status: DevicesStatus.loading));
    switch (await _getConnections(const NoParams())) {
      case Ok(:final value):
        emit(state.copyWith(status: DevicesStatus.ready, connections: value));
      case Err():
        emit(state.copyWith(status: DevicesStatus.failure));
    }
  }

  void _notify(
    Emitter<DevicesState> emit,
    DevicesNotice notice,
    IntegrationProvider provider, {
    int completed = 0,
  }) => emit(
    state.copyWith(
      notice: notice,
      noticeProvider: provider,
      completedSessions: completed,
      noticeId: state.noticeId + 1,
    ),
  );

  Future<void> _onConnect(
    DevicesConnectRequested e,
    Emitter<DevicesState> emit,
  ) async {
    switch (await _connect(e.provider)) {
      case Ok():
        emit(
          state.copyWith(
            oauth: OAuthOutcome(e.provider),
            oauthId: state.oauthId + 1,
          ),
        );
      case Err(
        failure: IntegrationFailure(
          type: IntegrationFailureType.accountLinkedElsewhere,
        ),
      ):
        emit(
          state.copyWith(
            oauth: OAuthOutcome(e.provider, linkedElsewhere: true),
            oauthId: state.oauthId + 1,
          ),
        );
      case Err(
        failure: IntegrationFailure(type: IntegrationFailureType.cancelled),
      ):
        break;
      case Err(
        failure: IntegrationFailure(
          type: IntegrationFailureType.permissionDenied,
        ),
      ):
        _notify(emit, DevicesNotice.permissionDenied, e.provider);
      case Err():
        _notify(emit, DevicesNotice.connectFailed, e.provider);
    }
  }

  Future<void> _syncAndNotify(
    IntegrationProvider provider,
    Emitter<DevicesState> emit,
  ) async {
    switch (await _sync(provider)) {
      case Ok(:final value):
        _notify(
          emit,
          DevicesNotice.synced,
          provider,
          completed: value.completedSessionIds.length,
        );
      case Err():
        _notify(emit, DevicesNotice.syncFailed, provider);
    }
  }

  Future<void> _onSync(DevicesSyncRequested e, Emitter<DevicesState> emit) =>
      _syncAndNotify(e.provider, emit);

  Future<void> _onDisconnect(
    DevicesDisconnectConfirmed e,
    Emitter<DevicesState> emit,
  ) async {
    switch (await _disconnect(e.provider)) {
      case Ok():
        _notify(emit, DevicesNotice.unlinked, e.provider);
      case Err():
        _notify(emit, DevicesNotice.connectFailed, e.provider);
    }
  }

  Future<void> _onSettings(
    DevicesSettingsRequested e,
    Emitter<DevicesState> emit,
  ) async {
    await _openSettings();
    switch (await _connect(e.provider)) {
      case Ok():
        await _syncAndNotify(e.provider, emit);
      case Err(
        failure: IntegrationFailure(
          type: IntegrationFailureType.permissionDenied,
        ),
      ):
        _notify(emit, DevicesNotice.permissionDenied, e.provider);
      case Err():
        _notify(emit, DevicesNotice.connectFailed, e.provider);
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
