import '../../domain/entities/club_content.dart';
import 'clubs_exception.dart';

/// Elegir y subir el logo de un club, o la foto o la ruta de un destacado.
/// Detrás de una interfaz: la cámara y la galería necesitan un paquete sin
/// acordar.
abstract interface class ClubMediaSource {
  /// Dirección del archivo subido. Lanza `ClubsException`.
  Future<String> pickLogo();
  Future<String> pickMedia(ClubHighlightKind kind);
}

/// Aún no disponible: la app dice «Muy pronto».
class UnavailableClubMediaSource implements ClubMediaSource {
  const UnavailableClubMediaSource();

  static const _error = ClubsException(ClubsException.mediaUnavailable);

  @override
  Future<String> pickLogo() async => throw _error;

  @override
  Future<String> pickMedia(ClubHighlightKind kind) async => throw _error;
}
