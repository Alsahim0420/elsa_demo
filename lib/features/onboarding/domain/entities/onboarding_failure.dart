import '../../../../core/error/failure.dart';

enum OnboardingFailureType {
  /// No se pudo guardar el avance («No pudimos guardar tu avance»).
  saveFailed,

  /// No se pudo conectar la integración.
  connectFailed,

  /// La persona negó el permiso del sistema (Apple Health).
  permissionDenied,

  /// No se pudo cargar (p. ej. el catálogo de objetivos).
  loadFailed,

  unknown,
}

/// Fallo del onboarding y los primeros pasos.
class OnboardingFailure extends Failure {
  const OnboardingFailure(this.type);

  final OnboardingFailureType type;

  @override
  bool operator ==(Object other) =>
      other is OnboardingFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'OnboardingFailure($type)';
}
