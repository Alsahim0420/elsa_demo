part of 'health_permission_bloc.dart';

enum HealthPermissionStatus {
  /// Explicación (ACT-006).
  idle,

  /// Pidiendo el permiso y trayendo los entrenos.
  requesting,

  /// Conectado: vuelve a Dispositivos.
  connected,

  /// Negó el permiso: vuelve a Dispositivos con «Permiso denegado».
  denied,

  /// No se pudo conectar o sincronizar.
  failed,
}

final class HealthPermissionState {
  const HealthPermissionState({
    this.status = HealthPermissionStatus.idle,
    this.completedSessions = 0,
    this.attempt = 0,
  });

  final HealthPermissionStatus status;
  final int completedSessions;

  /// Sube con cada intento (avisa aunque el resultado se repita).
  final int attempt;

  HealthPermissionState copyWith({
    HealthPermissionStatus? status,
    int? completedSessions,
    int? attempt,
  }) => HealthPermissionState(
    status: status ?? this.status,
    completedSessions: completedSessions ?? this.completedSessions,
    attempt: attempt ?? this.attempt,
  );
}
