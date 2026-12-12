import '../../../../core/error/failure.dart';

enum SocialFailureType {
  offline,
  loadFailed,
  saveFailed,

  /// La publicación o la persona ya no está disponible.
  notFound,

  /// Esa sesión ya se compartió.
  alreadyShared,

  /// Título, texto o comentario no válido (no sale de la app).
  invalid,

  /// Elegir fotos aún no está disponible en la app.
  photoUnavailable,

  /// Sin perfil cargado (sin sesión).
  notLoaded,
  unknown,
}

class SocialFailure extends Failure {
  const SocialFailure(this.type);

  final SocialFailureType type;

  @override
  bool operator ==(Object other) =>
      other is SocialFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'SocialFailure($type)';
}
