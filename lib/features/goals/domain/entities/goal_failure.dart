import '../../../../core/error/failure.dart';

enum GoalFailureType {
  /// 409: el objetivo ya está en el catálogo para ese año.
  alreadyInCatalog,

  /// El GPX no es válido o pesa más de 10 MB.
  gpxInvalid,

  /// No se encontró la carrera (ni rutas propuestas).
  raceNotFound,

  /// Carreras por etapas o multideporte (no disponibles en esta versión).
  unsupportedFormat,

  /// Ya no quedan regeneraciones del plan.
  quotaExhausted,

  /// La acción es solo para Premium.
  premiumRequired,

  /// La persona cerró el selector de archivos (no se muestra error).
  cancelled,

  /// No se pudo cargar.
  loadFailed,

  /// No se pudo guardar.
  saveFailed,

  unknown,
}

/// Fallo de objetivos, planes de carrera y sesiones.
class GoalFailure extends Failure {
  const GoalFailure(this.type);

  final GoalFailureType type;

  @override
  bool operator ==(Object other) => other is GoalFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'GoalFailure($type)';
}
