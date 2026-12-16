import '../../../../core/error/result.dart';
import '../entities/event.dart';

/// Lo que hace el teléfono por un evento. Cada cosa pide un paquete que aún
/// no está en la app (por decidir con Pablo); mientras, devuelve
/// `EventFailureType.unavailable` y la app dice «Muy pronto».
///
/// - Abrir en mapas y enlaces externos (Wompi, inscripción externa, fotos):
///   `url_launcher`.
/// - Cerca de mí: `geolocator` (permiso de ubicación en uso).
/// - Añadir al calendario: `add_2_calendar` o `device_calendar` (permiso de
///   calendario).
/// - Recordatorio local: `flutter_local_notifications` (permiso de
///   notificaciones).
/// - Leer el QR de una entrada: `mobile_scanner` (cámara).
/// - Logo de un patrocinador: `image_picker` (galería).
/// - Compartir fuera de la app: `share_plus`.
abstract interface class EventDevice {
  Future<Result<void>> openInMaps(EventPlace place);
  Future<Result<void>> openLink(String url);
  Future<Result<void>> addToCalendar(Event event);
  Future<Result<void>> scheduleReminder(Event event);

  /// Ciudad más cercana (para «Cerca de mí»).
  Future<Result<String>> nearbyCity();

  /// Código leído de un QR.
  Future<Result<String>> scanTicket();

  /// Logo elegido y subido: su URL.
  Future<Result<String>> pickSponsorLogo();
  Future<Result<void>> shareOutside(Event event);
}
