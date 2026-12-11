import '../../../../core/error/result.dart';
import '../../domain/entities/live_tracking.dart';
import '../../domain/entities/tracking_failure.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/live_tracking_remote_data_source.dart';
import '../datasources/location_data_source.dart';
import '../datasources/tracking_exception.dart';
import '../models/tracking_models.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  const TrackingRepositoryImpl({
    required this._remote,
    required this._location,
  });

  final LiveTrackingRemoteDataSource _remote;
  final LocationDataSource _location;

  @override
  Future<Result<TrackingSetup>> getSetup() async {
    try {
      final contacts = await _remote.fetchContacts();
      final active = await _remote.fetchActive();
      return Ok(
        TrackingSetup(
          contacts: [for (final c in contacts) c.toEntity()],
          active: active?.toEntity(),
        ),
      );
    } catch (_) {
      return const Err(TrackingFailure(TrackingFailureType.loadFailed));
    }
  }

  @override
  Future<bool> hasBackgroundLocation() => _location.hasBackgroundPermission();

  @override
  Future<void> openLocationSettings() => _location.openSettings();

  @override
  Future<Result<LiveTracking>> start({
    required List<TrackingContact> contacts,
    String? otherPhone,
    bool replace = false,
  }) async {
    try {
      final tracking = await _remote.start([
        for (final c in contacts)
          TrackingRecipientModel(name: c.name, phone: c.phone),
        if (otherPhone != null) TrackingRecipientModel(phone: otherPhone),
      ], replace: replace);
      return Ok(tracking.toEntity());
    } on TrackingException catch (e) {
      return Err(
        TrackingFailure(
          e.code == TrackingException.alreadyActive
              ? TrackingFailureType.alreadyActive
              : TrackingFailureType.startFailed,
        ),
      );
    } catch (_) {
      return const Err(TrackingFailure(TrackingFailureType.startFailed));
    }
  }

  @override
  Future<Result<void>> stop(String id) async {
    try {
      await _remote.stop(id);
      return const Ok(null);
    } catch (_) {
      return const Err(TrackingFailure(TrackingFailureType.stopFailed));
    }
  }
}
