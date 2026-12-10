import '../../../../core/error/failure.dart';

enum TrainingFailureType {
  /// No se pudo cargar.
  loadFailed,

  /// No se pudo guardar.
  saveFailed,

  unknown,
}

/// Fallo de Entreno.
class TrainingFailure extends Failure {
  const TrainingFailure(this.type);

  final TrainingFailureType type;

  @override
  bool operator ==(Object other) =>
      other is TrainingFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'TrainingFailure($type)';
}
