import '../../../../core/error/result.dart';
import '../entities/live_tracking.dart';

abstract interface class TrackingRepository {
  Future<Result<TrackingSetup>> getSetup();

  /// Si hay permiso de ubicación en segundo plano.
  Future<bool> hasBackgroundLocation();

  /// Abre los ajustes de ubicación del sistema.
  Future<void> openLocationSettings();

  /// Empieza a compartir. Con [replace] cierra antes el que esté activo.
  Future<Result<LiveTracking>> start({
    required List<TrackingContact> contacts,
    String? otherPhone,
    bool replace = false,
  });

  /// «Cortar».
  Future<Result<void>> stop(String id);
}
