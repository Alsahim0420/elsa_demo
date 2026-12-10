part of 'device_connect_bloc.dart';

enum DeviceConnectStatus { idle, saving, done, failure }

final class DeviceConnectState {
  const DeviceConnectState({
    required this.available,
    this.statuses = const {},
    this.connecting = const {},
    this.pendingDestination,
    this.status = DeviceConnectStatus.idle,
    this.failure,
    this.failedIntegration,
  });

  factory DeviceConnectState.from(
    OnboardingProgress progress, {
    required List<Integration> available,
  }) => DeviceConnectState(
    available: available,
    statuses: progress.integrations,
    pendingDestination: progress.pendingDestination,
  );

  final List<Integration> available;
  final Map<Integration, ConnectionStatus> statuses;

  /// Integraciones esperando respuesta (su interruptor se deshabilita).
  final Set<Integration> connecting;

  /// Variante «Con destino de un enlace».
  final String? pendingDestination;
  final DeviceConnectStatus status;
  final Failure? failure;

  /// Integración que falló al conectar (para el aviso).
  final Integration? failedIntegration;

  ConnectionStatus statusOf(Integration i) =>
      statuses[i] ?? ConnectionStatus.disconnected;

  /// «Con dispositivo»: aparece «Continuar».
  bool get hasConnected => statuses.values.contains(ConnectionStatus.connected);

  /// Apple Health quedó sin permiso: se muestra el aviso con «Abrir Ajustes».
  bool get healthDenied =>
      available.contains(Integration.appleHealth) &&
      statusOf(Integration.appleHealth) == ConnectionStatus.denied;

  bool get isSaving => status == DeviceConnectStatus.saving;

  DeviceConnectState copyWith({
    Map<Integration, ConnectionStatus>? statuses,
    Set<Integration>? connecting,
    DeviceConnectStatus? status,
    Failure? Function()? failure,
    Integration? Function()? failedIntegration,
  }) => DeviceConnectState(
    available: available,
    statuses: statuses ?? this.statuses,
    connecting: connecting ?? this.connecting,
    pendingDestination: pendingDestination,
    status: status ?? this.status,
    failure: failure != null ? failure() : this.failure,
    failedIntegration: failedIntegration != null
        ? failedIntegration()
        : this.failedIntegration,
  );
}
