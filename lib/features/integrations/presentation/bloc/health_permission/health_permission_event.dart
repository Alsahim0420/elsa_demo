part of 'health_permission_bloc.dart';

sealed class HealthPermissionEvent {
  const HealthPermissionEvent();
}

/// «Continuar»: pide el permiso del sistema y, si lo da, sincroniza.
final class HealthContinuePressed extends HealthPermissionEvent {
  const HealthContinuePressed();
}
