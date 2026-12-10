import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/integration.dart';
import '../../../domain/entities/onboarding_progress.dart';
import '../../../domain/usecases/complete_entry.dart';
import '../../../domain/usecases/get_available_integrations.dart';
import '../../../domain/usecases/open_permission_settings.dart';
import '../../../domain/usecases/set_integration.dart';
import '../../../domain/usecases/watch_onboarding.dart';

part 'device_connect_event.dart';
part 'device_connect_state.dart';

/// Pantalla de dispositivo: conectar relojes y apps, y terminar la entrada.
class DeviceConnectBloc extends Bloc<DeviceConnectEvent, DeviceConnectState> {
  DeviceConnectBloc({
    required this._setIntegration,
    required this._completeEntry,
    required this._openPermissionSettings,
    required GetAvailableIntegrations getAvailableIntegrations,
    required WatchOnboarding watchOnboarding,
  }) : super(
         DeviceConnectState.from(
           watchOnboarding.current ?? const OnboardingProgress(),
           available: getAvailableIntegrations(),
         ),
       ) {
    on<DeviceToggled>(_onToggled);
    on<DeviceEntryFinished>(_onFinished);
    on<DevicePermissionSettingsRequested>(
      (e, emit) => _openPermissionSettings(),
    );
  }

  final SetIntegration _setIntegration;
  final CompleteEntry _completeEntry;
  final OpenPermissionSettings _openPermissionSettings;

  Future<void> _onToggled(
    DeviceToggled e,
    Emitter<DeviceConnectState> emit,
  ) async {
    emit(
      state.copyWith(
        connecting: {...state.connecting, e.integration},
        failure: () => null,
        failedIntegration: () => null,
        status: DeviceConnectStatus.idle,
      ),
    );
    final result = await _setIntegration(
      SetIntegrationParams(e.integration, connected: e.connected),
    );
    final connecting = {...state.connecting}..remove(e.integration);
    switch (result) {
      case Ok<OnboardingProgress>(:final value):
        emit(
          state.copyWith(connecting: connecting, statuses: value.integrations),
        );
      case Err<OnboardingProgress>(:final failure):
        emit(
          state.copyWith(
            connecting: connecting,
            failure: () => failure,
            failedIntegration: () => e.integration,
          ),
        );
    }
  }

  Future<void> _onFinished(
    DeviceEntryFinished e,
    Emitter<DeviceConnectState> emit,
  ) async {
    emit(
      state.copyWith(
        status: DeviceConnectStatus.saving,
        failure: () => null,
        failedIntegration: () => null,
      ),
    );
    final result = await _completeEntry(const NoParams());
    // Al terminar, la redirección lleva a Inicio.
    emit(switch (result) {
      Ok() => state.copyWith(status: DeviceConnectStatus.done),
      Err(:final failure) => state.copyWith(
        status: DeviceConnectStatus.failure,
        failure: () => failure,
      ),
    });
  }
}
