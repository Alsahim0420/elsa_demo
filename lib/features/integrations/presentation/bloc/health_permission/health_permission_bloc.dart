import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/integration_failure.dart';
import '../../../domain/entities/integration_provider.dart';
import '../../../domain/usecases/connect_integration.dart';
import '../../../domain/usecases/sync_integration.dart';

part 'health_permission_event.dart';
part 'health_permission_state.dart';

/// Permiso de salud (ACT-006): explica qué se lee, pide el permiso y trae
/// los entrenos de los últimos 30 días.
class HealthPermissionBloc
    extends Bloc<HealthPermissionEvent, HealthPermissionState> {
  HealthPermissionBloc({
    required this._connect,
    required this._sync,
    this.provider = IntegrationProvider.appleHealth,
  }) : super(const HealthPermissionState()) {
    on<HealthContinuePressed>(_onContinue);
  }

  final ConnectIntegration _connect;
  final SyncIntegration _sync;
  final IntegrationProvider provider;

  Future<void> _onContinue(
    HealthContinuePressed e,
    Emitter<HealthPermissionState> emit,
  ) async {
    if (state.status == HealthPermissionStatus.requesting) return;
    emit(state.copyWith(status: HealthPermissionStatus.requesting));
    final attempt = state.attempt + 1;
    switch (await _connect(provider)) {
      case Ok():
        break;
      case Err(
        failure: IntegrationFailure(
          type: IntegrationFailureType.permissionDenied,
        ),
      ):
        emit(
          state.copyWith(
            status: HealthPermissionStatus.denied,
            attempt: attempt,
          ),
        );
        return;
      case Err():
        emit(
          state.copyWith(
            status: HealthPermissionStatus.failed,
            attempt: attempt,
          ),
        );
        return;
    }
    switch (await _sync(provider)) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: HealthPermissionStatus.connected,
            completedSessions: value.completedSessionIds.length,
            attempt: attempt,
          ),
        );
      case Err():
        // Quedó conectado; Dispositivos muestra «Error» y deja reintentar.
        emit(
          state.copyWith(
            status: HealthPermissionStatus.failed,
            attempt: attempt,
          ),
        );
    }
  }
}
