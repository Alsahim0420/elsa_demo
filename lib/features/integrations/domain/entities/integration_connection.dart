import 'integration_provider.dart';

/// Estado de una integración (badge del «Ítem de dispositivo»).
enum IntegrationStatus {
  disconnected,

  /// Autorizando la cuenta o pidiendo el permiso.
  connecting,

  /// Trayendo actividades.
  syncing,
  connected,

  /// La última sincronización falló.
  error,

  /// Se negó el permiso del sistema (Apple Health).
  permissionDenied,

  /// El proveedor revocó o venció el acceso: hay que autorizar otra vez.
  reconnectRequired;

  /// Ligada a la cuenta (el interruptor va encendido).
  bool get isLinked => this == syncing || this == connected || this == error;
}

/// Conexión de la persona con un proveedor.
class IntegrationConnection {
  const IntegrationConnection({
    required this.provider,
    this.status = IntegrationStatus.disconnected,
    this.lastSyncAt,
  });

  final IntegrationProvider provider;
  final IntegrationStatus status;

  /// «Última sincronización: hoy, 6:12 a. m.».
  final DateTime? lastSyncAt;

  IntegrationConnection copyWith({
    IntegrationStatus? status,
    DateTime? Function()? lastSyncAt,
  }) => IntegrationConnection(
    provider: provider,
    status: status ?? this.status,
    lastSyncAt: lastSyncAt != null ? lastSyncAt() : this.lastSyncAt,
  );
}
