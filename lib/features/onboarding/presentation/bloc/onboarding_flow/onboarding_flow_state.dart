part of 'onboarding_flow_bloc.dart';

enum OnboardingFlowStatus { active, finishing, finished }

final class OnboardingFlowState {
  const OnboardingFlowState({
    required this.steps,
    this.index = 0,
    this.status = OnboardingFlowStatus.active,
    this.failure,
  });

  /// Los pasos pendientes al abrir. Si no queda ninguno (no debería
  /// abrirse), se muestra el último paso para poder salir.
  factory OnboardingFlowState.from(OnboardingProgress progress) {
    final pending = progress.pendingEntrySteps;
    return OnboardingFlowState(
      steps: pending.isEmpty ? const [GettingStartedStep.syncDevices] : pending,
    );
  }

  /// Pasos que se muestran, en orden.
  final List<GettingStartedStep> steps;

  /// Paso actual dentro de [steps].
  final int index;
  final OnboardingFlowStatus status;

  /// Fallo al cerrar («No pudimos guardar tu avance»).
  final Failure? failure;

  GettingStartedStep get step => steps[index];
  bool get isFirst => index == 0;
  bool get isLast => index == steps.length - 1;
  bool get isBusy => status == OnboardingFlowStatus.finishing;

  OnboardingFlowState copyWith({
    int? index,
    OnboardingFlowStatus? status,
    Failure? Function()? failure,
  }) => OnboardingFlowState(
    steps: steps,
    index: index ?? this.index,
    status: status ?? this.status,
    failure: failure != null ? failure() : this.failure,
  );
}
