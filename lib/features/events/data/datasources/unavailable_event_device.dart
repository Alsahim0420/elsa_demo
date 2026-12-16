import '../../../../core/error/result.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_failure.dart';
import '../../domain/repositories/event_device.dart';

/// Sin los paquetes del teléfono todavía: todo responde «no disponible» y
/// la app dice «Muy pronto». Ver `EventDevice` para el paquete de cada uno.
class UnavailableEventDevice implements EventDevice {
  const UnavailableEventDevice();

  static const _no = Err<Never>(EventFailure(EventFailureType.unavailable));

  @override
  Future<Result<void>> openInMaps(EventPlace place) async => _no;
  @override
  Future<Result<void>> openLink(String url) async => _no;
  @override
  Future<Result<void>> addToCalendar(Event event) async => _no;
  @override
  Future<Result<void>> scheduleReminder(Event event) async => _no;
  @override
  Future<Result<String>> nearbyCity() async => _no;
  @override
  Future<Result<String>> scanTicket() async => _no;
  @override
  Future<Result<String>> pickSponsorLogo() async => _no;
  @override
  Future<Result<void>> shareOutside(Event event) async => _no;
}
