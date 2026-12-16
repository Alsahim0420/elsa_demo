import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/event.dart';
import '../repositories/event_device.dart';

/// «Cómo llegar»: abre el punto de salida en mapas.
class OpenEventInMaps extends UseCase<void, EventPlace> {
  const OpenEventInMaps(this._device);
  final EventDevice _device;

  @override
  Future<Result<void>> call(EventPlace params) => _device.openInMaps(params);
}

/// Enlace externo: inscripción, pasarela o fotos.
class OpenEventLink extends UseCase<void, String> {
  const OpenEventLink(this._device);
  final EventDevice _device;

  @override
  Future<Result<void>> call(String params) => _device.openLink(params);
}

/// «Añadir al calendario» (propuesto).
class ExportEventToCalendar extends UseCase<void, Event> {
  const ExportEventToCalendar(this._device);
  final EventDevice _device;

  @override
  Future<Result<void>> call(Event params) => _device.addToCalendar(params);
}

/// «Recordármelo» (propuesto): aviso local antes de empezar.
class ScheduleEventReminder extends UseCase<void, Event> {
  const ScheduleEventReminder(this._device);
  final EventDevice _device;

  @override
  Future<Result<void>> call(Event params) => _device.scheduleReminder(params);
}

/// «Cerca de mí» en la hoja «Ubicación».
class FindNearbyCity extends UseCase<String, NoParams> {
  const FindNearbyCity(this._device);
  final EventDevice _device;

  @override
  Future<Result<String>> call(NoParams params) => _device.nearbyCity();
}

/// Leer el QR de una entrada (EVT-026).
class ScanTicket extends UseCase<String, NoParams> {
  const ScanTicket(this._device);
  final EventDevice _device;

  @override
  Future<Result<String>> call(NoParams params) => _device.scanTicket();
}

/// «Agregar patrocinador» (EVT-005).
class PickSponsorLogo extends UseCase<String, NoParams> {
  const PickSponsorLogo(this._device);
  final EventDevice _device;

  @override
  Future<Result<String>> call(NoParams params) => _device.pickSponsorLogo();
}

/// Compartir fuera de la app.
class ShareEventOutside extends UseCase<void, Event> {
  const ShareEventOutside(this._device);
  final EventDevice _device;

  @override
  Future<Result<void>> call(Event params) => _device.shareOutside(params);
}
