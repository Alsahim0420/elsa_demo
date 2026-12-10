import '../../../../core/error/failure.dart';

enum HomeFailureType {
  /// No se pudo cargar (sin conexión o el servidor falló).
  loadFailed,

  unknown,
}

/// Fallo de Inicio.
class HomeFailure extends Failure {
  const HomeFailure(this.type);

  final HomeFailureType type;

  @override
  bool operator ==(Object other) => other is HomeFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'HomeFailure($type)';
}
