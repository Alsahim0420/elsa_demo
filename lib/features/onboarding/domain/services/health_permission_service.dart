import '../entities/health_permission.dart';

/// Permiso de salud del sistema (Apple Health). La implementación real usará
/// HealthKit; por ahora es simulada.
abstract interface class HealthPermissionService {
  /// Si la plataforma lo ofrece (solo iOS).
  bool get isAvailable;

  Future<HealthPermissionStatus> request();

  Future<void> openSettings();
}
