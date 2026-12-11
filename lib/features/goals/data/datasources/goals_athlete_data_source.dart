import '../../../onboarding/domain/usecases/watch_onboarding.dart';
import '../../../profile/domain/usecases/watch_profile.dart';

/// Lo que objetivos necesita de los datos de la persona: su peso (del
/// perfil) y el plan con que entrena (del onboarding).
abstract interface class GoalsAthleteDataSource {
  double? get weightKg;

  /// Nombre del plan creado en el asistente (p. ej. «Mantener la forma»).
  String? get currentPlanName;
}

/// Lee el perfil y el progreso del onboarding.
class OnboardingAthleteDataSource implements GoalsAthleteDataSource {
  const OnboardingAthleteDataSource(this._watchOnboarding, this._watchProfile);
  final WatchOnboarding _watchOnboarding;
  final WatchProfile _watchProfile;

  @override
  double? get weightKg => _watchProfile.current?.body.weightKg;

  @override
  String? get currentPlanName {
    final name = _watchOnboarding.current?.plan?.goalName;
    return name == null || name.isEmpty ? null : name;
  }
}
