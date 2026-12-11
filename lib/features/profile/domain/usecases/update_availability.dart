import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';
import '../entities/profile_failure.dart';

/// Guarda la disponibilidad semanal (PER-013).
class UpdateAvailability extends UseCase<Profile, WeeklyAvailability> {
  const UpdateAvailability(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<Profile>> call(WeeklyAvailability value) {
    final current = _repository.current;
    if (current == null) {
      return Future.value(
        const Err(ProfileFailure(ProfileFailureType.notLoaded)),
      );
    }
    return _repository.save(current.copyWith(availability: value));
  }
}
