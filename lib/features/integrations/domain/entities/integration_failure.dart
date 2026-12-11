import '../../../../core/error/failure.dart';

enum IntegrationFailureType {
  /// La cuenta del proveedor ya está ligada a otro perfil de ELSA.
  accountLinkedElsewhere,

  /// La persona cerró la autorización: no se muestra error.
  cancelled,

  /// Se negó el permiso del sistema.
  permissionDenied,

  /// Falló la sincronización.
  syncFailed,

  loadFailed,
  saveFailed,
  unknown,
}

/// Fallo de integraciones.
class IntegrationFailure extends Failure {
  const IntegrationFailure(this.type);

  final IntegrationFailureType type;

  @override
  bool operator ==(Object other) =>
      other is IntegrationFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'IntegrationFailure($type)';
}
