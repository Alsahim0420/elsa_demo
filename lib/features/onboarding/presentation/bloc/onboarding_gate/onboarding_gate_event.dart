part of 'onboarding_gate_bloc.dart';

sealed class OnboardingGateEvent {
  const OnboardingGateEvent();
}

/// Cambió la persona con sesión (`null` al salir).
final class OnboardingUserChanged extends OnboardingGateEvent {
  const OnboardingUserChanged(this.userId, {this.name = ''});
  final String? userId;

  /// Nombre de la cuenta (crea el perfil de una cuenta nueva).
  final String name;
}

final class _OnboardingProgressUpdated extends OnboardingGateEvent {
  const _OnboardingProgressUpdated(this.progress);
  final OnboardingProgress? progress;
}
