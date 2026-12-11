import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/live_tracking.dart';
import '../entities/tracking_failure.dart';
import '../repositories/tracking_repository.dart';
import '../validators/tracking_validators.dart';

/// Contactos y seguimiento activo.
class LoadTrackingSetup extends UseCase<TrackingSetup, NoParams> {
  const LoadTrackingSetup(this._repository);
  final TrackingRepository _repository;

  @override
  Future<Result<TrackingSetup>> call(NoParams params) => _repository.getSetup();
}

class StartTrackingParams {
  const StartTrackingParams({
    required this.contacts,
    this.otherPhone = '',
    this.replace = false,
  });

  final List<TrackingContact> contacts;
  final String otherPhone;

  /// «Cerrar el primero»: cierra el seguimiento activo y empieza este.
  final bool replace;
}

/// Empieza a compartir: antes comprueba el permiso de ubicación en segundo
/// plano.
class StartTracking extends UseCase<LiveTracking, StartTrackingParams> {
  const StartTracking(this._repository);
  final TrackingRepository _repository;

  @override
  Future<Result<LiveTracking>> call(StartTrackingParams params) async {
    if (!await _repository.hasBackgroundLocation()) {
      return const Err(
        TrackingFailure(TrackingFailureType.locationPermissionMissing),
      );
    }
    final other = params.otherPhone.trim();
    return _repository.start(
      contacts: params.contacts,
      otherPhone: other.isEmpty ? null : TrackingValidators.digits(other),
      replace: params.replace,
    );
  }
}

class StopTracking extends UseCase<void, String> {
  const StopTracking(this._repository);
  final TrackingRepository _repository;

  @override
  Future<Result<void>> call(String id) => _repository.stop(id);
}

/// «Ir a Ajustes»: abre los ajustes y dice si ya hay permiso.
class OpenLocationSettings {
  const OpenLocationSettings(this._repository);
  final TrackingRepository _repository;

  Future<bool> call() async {
    await _repository.openLocationSettings();
    return _repository.hasBackgroundLocation();
  }
}
