import 'profile_exception.dart';

/// Elegir y subir la foto de perfil. La real necesitará un selector de
/// imágenes (`image_picker`, por decidir) y los permisos de cámara y fotos;
/// por ahora no hay.
abstract interface class ProfilePhotoSource {
  /// Devuelve la dirección de la foto subida. Lanza
  /// [ProfileException.photoUnsupported] si el formato no es JPG, PNG o
  /// WebP, [ProfileException.cancelled] si se cierra el selector y
  /// [ProfileException.photoUnavailable] si la app aún no puede elegir fotos.
  Future<String> pickAndUpload();
}

/// Sin selector: responde «no disponible». En pruebas, [next] simula lo
/// que pasaría con uno (una dirección o un código de error).
class FakeProfilePhotoSource implements ProfilePhotoSource {
  FakeProfilePhotoSource({
    this.latency = const Duration(milliseconds: 600),
    this.next,
  });

  final Duration latency;

  /// `https://…` para una foto subida, o un código de [ProfileException].
  String? next;

  @override
  Future<String> pickAndUpload() async {
    final result = next;
    if (result == null) {
      throw const ProfileException(ProfileException.photoUnavailable);
    }
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (!result.startsWith('http')) throw ProfileException(result);
    return result;
  }
}
