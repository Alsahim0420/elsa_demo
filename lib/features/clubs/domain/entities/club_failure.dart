import '../../../../core/error/failure.dart';

enum ClubFailureType {
  offline,
  loadFailed,
  saveFailed,

  /// El club, evento o reto ya no existe o no lo puedo ver.
  notFound,

  /// Mi rol no permite esa acción.
  forbidden,

  /// Soy el único administrador (CLUB-028).
  soleAdmin,

  /// El plan Free no deja entrar a más clubes.
  planLimit,
  nameTaken,

  /// Formulario no válido (no sale de la app).
  invalid,

  /// Elegir foto, logo o ruta aún no está disponible.
  mediaUnavailable,

  /// Sin perfil cargado (sin sesión).
  notLoaded,
  unknown,
}

class ClubFailure extends Failure {
  const ClubFailure(this.type);

  final ClubFailureType type;

  @override
  bool operator ==(Object other) => other is ClubFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'ClubFailure($type)';
}
