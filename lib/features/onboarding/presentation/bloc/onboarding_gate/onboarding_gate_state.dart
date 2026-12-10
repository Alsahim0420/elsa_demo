part of 'onboarding_gate_bloc.dart';

final class OnboardingGateState {
  const OnboardingGateState({
    this.stage = OnboardingStage.unknown,
    this.userId,
  });

  final OnboardingStage stage;

  /// Persona cuyo progreso se cargó (o se está cargando).
  final String? userId;

  OnboardingGateState copyWith({OnboardingStage? stage}) =>
      OnboardingGateState(stage: stage ?? this.stage, userId: userId);
}
