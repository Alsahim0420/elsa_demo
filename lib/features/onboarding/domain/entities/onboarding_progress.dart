import 'basic_profile.dart';
import 'getting_started.dart';
import 'integration.dart';
import 'training.dart';

/// En qué punto de la entrada está la persona. Decide la redirección.
enum OnboardingStage {
  /// Aún no se sabe (cargando el progreso).
  unknown,

  /// Quedan pasos de «Primeros pasos» con pantalla sin hacer: al abrir la
  /// app se muestran en páginas antes de Inicio.
  entryPending,

  /// Nada pendiente, o la persona ya terminó o saltó las páginas en esta
  /// apertura de la app: va a Inicio.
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

  /// Las páginas de primeros pasos ya se terminaron o saltaron en esta
  /// apertura de la app. El repositorio lo vuelve a `false` al cargar, para
  /// que se muestren otra vez mientras queden pasos pendientes.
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

  /// Pasos de «Primeros pasos» que tienen pantalla, en el orden de sus
  /// páginas al abrir la app: objetivos (asistente), datos básicos y, como
  /// «Último paso», dispositivos.
  static const entrySteps = [
    GettingStartedStep.seasonGoals,
    GettingStartedStep.completeProfile,
    GettingStartedStep.syncDevices,
  ];

  /// Los de [entrySteps] que faltan: cada uno es una página (el asistente,
  /// varias).
  List<GettingStartedStep> get pendingEntrySteps => [
    for (final step in entrySteps)
      if (!completedSteps.contains(step)) step,
  ];

  /// Las páginas solo se abren si queda algún paso pendiente y no se
  /// terminaron o saltaron ya en esta apertura.
  bool get hasPendingEntrySteps => pendingEntrySteps.isNotEmpty;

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
