import '../../../../core/error/result.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/live_tracking.dart';
import '../../domain/entities/tracking_failure.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/live_tracking_remote_data_source.dart';
import '../datasources/location_data_source.dart';
import '../datasources/tracking_exception.dart';
import '../models/tracking_models.dart';

/// Con [profile], el contacto de emergencia y la estatura salen del perfil
/// (fuente única); sin él, del servidor del seguimiento.
class TrackingRepositoryImpl implements TrackingRepository {
  const TrackingRepositoryImpl({
    required this._remote,
    required this._location,
    this._profile,
  });

  final LiveTrackingRemoteDataSource _remote;
  final LocationDataSource _location;
  final Profile? Function()? _profile;

  /// Contacto de emergencia del perfil con el celular en 10 dígitos.
  static List<TrackingContact> contactsOf(Profile profile) {
    final c = profile.personal.emergencyContact;
    if (c.isEmpty) return const [];
    var phone = c.phone.replaceAll(RegExp(r'\D'), '');
    if (phone.length == 12 && phone.startsWith('57')) {
      phone = phone.substring(2);
    }
    return [TrackingContact(id: 'emergencia', name: c.name, phone: phone)];
  }

  LiveTracking _withProfileHeight(LiveTracking t) {
    final cm = _profile?.call()?.body.heightCm;
    if (cm == null) return t;
    return LiveTracking(
      id: t.id,
      recipients: t.recipients,
      startedAt: t.startedAt,
      heightM: cm / 100,
    );
  }

  @override
  Future<Result<TrackingSetup>> getSetup() async {
    try {
      final profile = _profile?.call();
      final contacts = profile != null
          ? contactsOf(profile)
          : [for (final c in await _remote.fetchContacts()) c.toEntity()];
      final active = await _remote.fetchActive();
      return Ok(
        TrackingSetup(
          contacts: contacts,
          active: active == null ? null : _withProfileHeight(active.toEntity()),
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
      return Ok(_withProfileHeight(tracking.toEntity()));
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
