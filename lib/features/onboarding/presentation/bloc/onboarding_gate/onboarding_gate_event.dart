part of 'onboarding_gate_bloc.dart';

sealed class OnboardingGateEvent {
  const OnboardingGateEvent();
}

/// Cambió la persona con sesión (`null` al salir).
final class OnboardingUserChanged extends OnboardingGateEvent {
  const OnboardingUserChanged(this.userId);
  final String? userId;
}

final class _OnboardingProgressUpdated extends OnboardingGateEvent {
  const _OnboardingProgressUpdated(this.progress);
  final OnboardingProgress? progress;
}
