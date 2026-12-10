import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/basic_profile.dart';
import '../entities/onboarding_progress.dart';
import '../repositories/onboarding_repository.dart';

/// Guarda los datos básicos (se combinan con los que ya había).
class SaveBasicProfile extends UseCase<OnboardingProgress, BasicProfile> {
  const SaveBasicProfile(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Result<OnboardingProgress>> call(BasicProfile profile) {
    final current = _repository.current?.basicProfile ?? const BasicProfile();
    return _repository.saveBasicProfile(
      current.copyWith(
        birthDate: profile.birthDate,
        sex: profile.sex,
        weightKg: profile.weightKg,
        heightCm: profile.heightCm,
        level: profile.level,
      ),
    );
  }
}
