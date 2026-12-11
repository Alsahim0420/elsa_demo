import 'dart:async';

import '../../../../core/error/result.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/profile_failure.dart';
import '../../domain/entities/profile_summary.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_exception.dart';
import '../datasources/profile_photo_source.dart';
import '../datasources/profile_remote_data_source.dart';
import '../models/profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({required this._remote, required this._photos});

  final ProfileRemoteDataSource _remote;
  final ProfilePhotoSource _photos;
  final _changes = StreamController<Profile>.broadcast();

  String? _userId;
  String _name = '';
  Profile? _current;

  @override
  Stream<Profile> get profileChanges => _changes.stream;

  @override
  Profile? get current => _current;

  Profile _publish(Profile p) {
    _current = p;
    _changes.add(p);
    return p;
  }

  static const _notLoaded = Err<Profile>(
    ProfileFailure(ProfileFailureType.notLoaded),
  );

  @override
  Future<Result<Profile>> load(String userId, {String name = ''}) async {
    _userId = userId;
    _name = name;
    try {
      final model =
          await _remote.fetch(userId) ??
          await _remote.create(userId, name: name);
      // Si cambió de cuenta mientras cargaba, no se publica.
      if (_userId != userId) return _notLoaded;
      return Ok(_publish(model.toEntity()));
    } catch (_) {
      return const Err(ProfileFailure(ProfileFailureType.loadFailed));
    }
  }

  @override
  void clear() {
    _userId = null;
    _current = null;
  }

  @override
  Future<Result<Profile>> getProfile() async {
    final p = _current;
    if (p != null) return Ok(p);
    final id = _userId;
    if (id == null) return _notLoaded;
    return load(id, name: _name);
  }

  @override
  Future<Result<ProfileSummary>> getSummary(
    StatsPeriod period,
    StatsSport sport,
  ) async {
    final id = _userId;
    if (id == null) {
      return const Err(ProfileFailure(ProfileFailureType.notLoaded));
    }
    try {
      return Ok((await _remote.fetchSummary(id, period, sport)).toEntity());
    } catch (_) {
      return const Err(ProfileFailure(ProfileFailureType.loadFailed));
    }
  }

  @override
  Future<Result<Profile>> save(Profile profile) async {
    if (_userId == null) return _notLoaded;
    try {
      final saved = await _remote.save(ProfileModel.fromEntity(profile));
      return Ok(_publish(saved.toEntity()));
    } catch (_) {
      return const Err(ProfileFailure(ProfileFailureType.saveFailed));
    }
  }

  @override
  Future<Result<String>> changePhoto() async {
    final p = _current;
    if (p == null) {
      return const Err(ProfileFailure(ProfileFailureType.notLoaded));
    }
    try {
      final url = await _photos.pickAndUpload();
      return switch (await save(p.copyWith(photoUrl: () => url))) {
        Ok() => Ok(url),
        Err(:final failure) => Err(failure),
      };
    } on ProfileException catch (e) {
      return Err(
        ProfileFailure(switch (e.code) {
          ProfileException.photoUnsupported =>
            ProfileFailureType.photoUnsupported,
          ProfileException.photoUnavailable =>
            ProfileFailureType.photoUnavailable,
          ProfileException.cancelled => ProfileFailureType.cancelled,
          _ => ProfileFailureType.saveFailed,
        }),
      );
    } catch (_) {
      return const Err(ProfileFailure(ProfileFailureType.unknown));
    }
  }
}
