import 'social_exception.dart';

/// Elegir y subir una foto para una publicación. Detrás de una interfaz
/// porque la cámara y la galería necesitan un paquete sin acordar.
abstract interface class PostPhotoSource {
  /// Dirección de la foto subida. Lanza `SocialException`.
  Future<String> pickAndUpload();
}

/// Aún no disponible: la app dice «Muy pronto».
class UnavailablePostPhotoSource implements PostPhotoSource {
  const UnavailablePostPhotoSource();

  @override
  Future<String> pickAndUpload() async =>
      throw const SocialException(SocialException.photoUnavailable);
}
