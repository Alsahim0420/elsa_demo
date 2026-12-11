import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/onboarding_progress.dart';
import '../repositories/onboarding_repository.dart';

/// Persona con sesión: su id y su nombre (para crear el perfil si es nueva).
class OnboardingUser {
  const OnboardingUser(this.id, {this.name = ''});
  final String id;
  final String name;
}

/// Carga el progreso de la persona, con su perfil.
class LoadOnboarding extends UseCase<OnboardingProgress, OnboardingUser> {
  const LoadOnboarding(this._repository);
  final OnboardingRepository _repository;

  @override
  Future<Result<OnboardingProgress>> call(OnboardingUser user) =>
      _repository.load(user.id, name: user.name);
}
