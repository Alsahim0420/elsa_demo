part of 'device_connect_bloc.dart';

sealed class DeviceConnectEvent {
  const DeviceConnectEvent();
}

/// Interruptor de una integración.
final class DeviceToggled extends DeviceConnectEvent {
  const DeviceToggled(this.integration, {required this.connected});
  final Integration integration;
  final bool connected;
}

/// «Continuar» o «Después» en la entrada a la app.
final class DeviceEntryFinished extends DeviceConnectEvent {
  const DeviceEntryFinished();
}

/// «Abrir Ajustes» tras negar el permiso de Apple Health.
final class DevicePermissionSettingsRequested extends DeviceConnectEvent {
  const DevicePermissionSettingsRequested();
}
