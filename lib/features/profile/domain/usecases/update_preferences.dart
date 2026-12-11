import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';
import '../entities/profile_failure.dart';

/// Guarda unidades de distancia, deporte principal y notificaciones (PER-014).
class UpdatePreferences extends UseCase<Profile, ProfilePreferences> {
  const UpdatePreferences(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<Profile>> call(ProfilePreferences value) {
    final current = _repository.current;
    if (current == null) {
      return Future.value(
        const Err(ProfileFailure(ProfileFailureType.notLoaded)),
      );
    }
    return _repository.save(current.copyWith(preferences: value));
  }
}
