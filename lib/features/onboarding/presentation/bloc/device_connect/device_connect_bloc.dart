import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../domain/entities/integration.dart';
import '../../../domain/entities/onboarding_progress.dart';
import '../../../domain/usecases/get_available_integrations.dart';
import '../../../domain/usecases/open_permission_settings.dart';
import '../../../domain/usecases/set_integration.dart';
import '../../../domain/usecases/watch_onboarding.dart';

part 'device_connect_event.dart';
part 'device_connect_state.dart';

/// Pantalla de dispositivo: conectar relojes y apps. Cerrar las páginas de
/// primeros pasos lo hace `OnboardingFlowBloc`.
class DeviceConnectBloc extends Bloc<DeviceConnectEvent, DeviceConnectState> {
  DeviceConnectBloc({
    required this._setIntegration,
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
    on<DevicePermissionSettingsRequested>(
      (e, emit) => _openPermissionSettings(),
    );
  }

  final SetIntegration _setIntegration;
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
}
