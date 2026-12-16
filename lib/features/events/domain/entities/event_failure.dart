import '../../../../core/error/failure.dart';

enum EventFailureType {
  offline,
  loadFailed,
  saveFailed,

  /// Ya no existe o no lo puedo ver.
  notFound,

  /// Mi rol no permite esa acción.
  forbidden,

  /// Cupo lleno y sin lista de espera.
  full,

  /// Ya empezó, terminó, se canceló o pasó la fecha límite.
  closed,

  /// Con Free hay un máximo de eventos propios por venir.
  planLimit,

  /// Faltan datos del perfil para inscribirse (EVT-011).
  missingData,

  /// Formulario no válido (no sale de la app).
  invalid,

  /// Sin perfil cargado (sin sesión).
  notLoaded,

  /// El teléfono no lo permite todavía (mapas, calendario, cámara…).
  unavailable,
  unknown,
}

class EventFailure extends Failure {
  const EventFailure(this.type);

  final EventFailureType type;

  @override
  bool operator ==(Object other) => other is EventFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'EventFailure($type)';
}
