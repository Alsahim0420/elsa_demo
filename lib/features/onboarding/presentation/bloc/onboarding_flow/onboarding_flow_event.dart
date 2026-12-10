part of 'onboarding_flow_bloc.dart';

sealed class OnboardingFlowEvent {
  const OnboardingFlowEvent();
}

/// Paso terminado o saltado: va al siguiente o, en el último, cierra.
final class OnboardingFlowNextPressed extends OnboardingFlowEvent {
  const OnboardingFlowNextPressed();
}

/// Vuelve al paso anterior.
final class OnboardingFlowBackPressed extends OnboardingFlowEvent {
  const OnboardingFlowBackPressed();
}
