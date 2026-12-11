import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';
import '../entities/profile_failure.dart';

/// Guarda los datos personales (PER-007).
class UpdatePersonalData extends UseCase<Profile, PersonalData> {
  const UpdatePersonalData(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<Profile>> call(PersonalData value) {
    final current = _repository.current;
    if (current == null) {
      return Future.value(
        const Err(ProfileFailure(ProfileFailureType.notLoaded)),
      );
    }
    return _repository.save(current.copyWith(personal: value));
  }
}
