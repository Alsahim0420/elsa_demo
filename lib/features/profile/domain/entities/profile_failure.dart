import '../../../../core/error/failure.dart';

enum ProfileFailureType {
  loadFailed,
  saveFailed,

  /// No hay perfil cargado (sin sesión).
  notLoaded,

  /// «Formato no soportado. Usa JPG, PNG o WebP.»
  photoUnsupported,

  /// Cambiar la foto aún no está disponible en la app.
  photoUnavailable,

  /// Cerró el selector sin elegir: no se muestra error.
  cancelled,
  unknown,
}

class ProfileFailure extends Failure {
  const ProfileFailure(this.type);

  final ProfileFailureType type;

  @override
  bool operator ==(Object other) =>
      other is ProfileFailure && other.type == type;

  @override
  int get hashCode => type.hashCode;

  @override
  String toString() => 'ProfileFailure($type)';
}
