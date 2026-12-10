import '../../../onboarding/domain/usecases/watch_onboarding.dart';

/// Lo que objetivos necesita de los datos de la persona: su peso y el plan
/// con que entrena (los guarda el onboarding).
abstract interface class GoalsAthleteDataSource {
  double? get weightKg;

  /// Nombre del plan creado en el asistente (p. ej. «Mantener la forma»).
  String? get currentPlanName;
}

/// Lee el progreso del onboarding.
class OnboardingAthleteDataSource implements GoalsAthleteDataSource {
  const OnboardingAthleteDataSource(this._watchOnboarding);
  final WatchOnboarding _watchOnboarding;

  @override
  double? get weightKg => _watchOnboarding.current?.basicProfile.weightKg;

  @override
  String? get currentPlanName {
    final name = _watchOnboarding.current?.plan?.goalName;
    return name == null || name.isEmpty ? null : name;
  }
}
