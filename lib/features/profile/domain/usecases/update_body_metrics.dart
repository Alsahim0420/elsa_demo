import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';
import '../entities/profile_failure.dart';

/// Guarda peso, peso objetivo, altura, tipo corporal y dieta (PER-016).
class UpdateBodyMetrics extends UseCase<Profile, BodyMetrics> {
  const UpdateBodyMetrics(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<Profile>> call(BodyMetrics value) {
    final current = _repository.current;
    if (current == null) {
      return Future.value(
        const Err(ProfileFailure(ProfileFailureType.notLoaded)),
      );
    }
    return _repository.save(current.copyWith(body: value));
  }
}
