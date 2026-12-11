import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';
import '../entities/profile_failure.dart';

/// Guarda la privacidad (PER-015). Con menos de 18 años el perfil queda
/// solo para seguidores.
class UpdatePrivacy extends UseCase<Profile, PrivacySettings> {
  const UpdatePrivacy(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final ProfileRepository _repository;
  final DateTime Function() _now;
  @override
  Future<Result<Profile>> call(PrivacySettings value) {
    final current = _repository.current;
    if (current == null) {
      return Future.value(
        const Err(ProfileFailure(ProfileFailureType.notLoaded)),
      );
    }
    return _repository.save(
      current.copyWith(
        privacy: current.isMinor(_now())
            ? value.copyWith(profile: ProfileVisibility.followers)
            : value,
      ),
    );
  }
}
