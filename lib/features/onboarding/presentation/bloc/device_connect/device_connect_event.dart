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

/// «Abrir Ajustes» tras negar el permiso de Apple Health.
final class DevicePermissionSettingsRequested extends DeviceConnectEvent {
  const DevicePermissionSettingsRequested();
}
