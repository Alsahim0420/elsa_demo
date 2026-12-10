import 'basic_profile.dart';
import 'getting_started.dart';
import 'integration.dart';
import 'training.dart';

/// En qué punto de la entrada está la persona. Decide la redirección.
enum OnboardingStage {
  /// Aún no se sabe (cargando el progreso).
  unknown,

  /// Falta la pantalla de dispositivo (se hace o se salta con «Después»).
  entryPending,

  /// Entrada hecha: va a Inicio.
  done,
}

/// Todo lo que se recoge en el onboarding y los primeros pasos, por persona.
class OnboardingProgress {
  const OnboardingProgress({
    this.entryCompleted = false,
    this.pendingDestination,
    this.integrations = const {},
    this.basicProfile = const BasicProfile(),
    this.gettingStarted = const GettingStartedPrefs(),
    this.draft,
    this.plan,
  });

  /// La pantalla de dispositivo ya se hizo o se saltó.
  final bool entryCompleted;

  /// Destino de un enlace que trajo a la persona (p. ej. un evento).
  final String? pendingDestination;
  final Map<Integration, ConnectionStatus> integrations;
  final BasicProfile basicProfile;
  final GettingStartedPrefs gettingStarted;

  /// Borrador del asistente, para retomarlo.
  final TrainingDraft? draft;

  /// Plan creado al terminar el asistente.
  final TrainingPlanSummary? plan;

  /// El onboarding solo se abre si quedan pasos suyos sin completar (plan o
  /// dispositivo) y no se terminó o saltó ya la entrada.
  bool get hasPendingEntrySteps => plan == null || !hasConnectedIntegration;

  OnboardingStage get stage => entryCompleted || !hasPendingEntrySteps
      ? OnboardingStage.done
      : OnboardingStage.entryPending;

  ConnectionStatus statusOf(Integration i) =>
      integrations[i] ?? ConnectionStatus.disconnected;

  bool get hasConnectedIntegration =>
      integrations.values.contains(ConnectionStatus.connected);

  /// Pasos hechos de «Primeros pasos». Los que aún no tienen pantalla
  /// (equipo IA, comunidad, eventos, nutrición) no se marcan.
  Set<GettingStartedStep> get completedSteps => {
    if (basicProfile.isComplete) GettingStartedStep.completeProfile,
    if (hasConnectedIntegration) GettingStartedStep.syncDevices,
    if (plan != null) GettingStartedStep.seasonGoals,
  };

  OnboardingProgress copyWith({
    bool? entryCompleted,
    String? Function()? pendingDestination,
    Map<Integration, ConnectionStatus>? integrations,
    BasicProfile? basicProfile,
    GettingStartedPrefs? gettingStarted,
    TrainingDraft? Function()? draft,
    TrainingPlanSummary? Function()? plan,
  }) => OnboardingProgress(
    entryCompleted: entryCompleted ?? this.entryCompleted,
    pendingDestination: pendingDestination != null
        ? pendingDestination()
        : this.pendingDestination,
    integrations: integrations ?? this.integrations,
    basicProfile: basicProfile ?? this.basicProfile,
    gettingStarted: gettingStarted ?? this.gettingStarted,
    draft: draft != null ? draft() : this.draft,
    plan: plan != null ? plan() : this.plan,
  );
}
