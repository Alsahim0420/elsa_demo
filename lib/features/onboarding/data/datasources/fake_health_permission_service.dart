import 'package:flutter/foundation.dart';

import '../../domain/entities/health_permission.dart';
import '../../domain/services/health_permission_service.dart';

/// Permiso de Apple Health simulado. Por defecto solo se ofrece en iOS;
/// [result] decide qué «responde» la persona.
class FakeHealthPermissionService implements HealthPermissionService {
  FakeHealthPermissionService({
    bool? available,
    this.result = HealthPermissionStatus.granted,
  }) : isAvailable = available ?? defaultTargetPlatform == TargetPlatform.iOS;

  @override
  final bool isAvailable;

  HealthPermissionStatus result;

  /// Veces que se abrieron los ajustes (tests).
  int settingsOpened = 0;

  @override
  Future<HealthPermissionStatus> request() async => result;

  @override
  Future<void> openSettings() async => settingsOpened++;
}
