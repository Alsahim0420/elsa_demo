part of 'devices_bloc.dart';

sealed class DevicesEvent {
  const DevicesEvent();
}

final class DevicesStarted extends DevicesEvent {
  const DevicesStarted();
}

final class DevicesRetried extends DevicesEvent {
  const DevicesRetried();
}

/// «Conectar», «Reconectar» o encender el interruptor de un proveedor con
/// autorización web (OAuth).
final class DevicesConnectRequested extends DevicesEvent {
  const DevicesConnectRequested(this.provider);
  final IntegrationProvider provider;
}

/// «Sincronizar ahora».
final class DevicesSyncRequested extends DevicesEvent {
  const DevicesSyncRequested(this.provider);
  final IntegrationProvider provider;
}

/// Confirmó «Desconectar» en el diálogo.
final class DevicesDisconnectConfirmed extends DevicesEvent {
  const DevicesDisconnectConfirmed(this.provider);
  final IntegrationProvider provider;
}

/// «Reconectar» con el permiso de salud negado: abre los ajustes y, al
/// volver, intenta de nuevo.
final class DevicesSettingsRequested extends DevicesEvent {
  const DevicesSettingsRequested(this.provider);
  final IntegrationProvider provider;
}

final class _DevicesConnectionsChanged extends DevicesEvent {
  const _DevicesConnectionsChanged(this.connections);
  final List<IntegrationConnection> connections;
}
