part of 'training_wizard_bloc.dart';

/// Secciones del paso «Cuéntanos de ti».
enum AboutYouSection { level, weightHeight, birthDate }

enum TrainingWizardStatus { editing, saving, creatingPlan, finished }

final class TrainingWizardState {
  const TrainingWizardState({
    required this.today,
    this.step = WizardStep.goal,
    this.draft = const TrainingDraft(),
    this.skipped = const {},
    this.level,
    this.weight = '',
    this.height = '',
    this.birthDate = '',
    this.openSection,
    this.goals = const [],
    this.goalsLoading = false,
    this.goalsFailure,
    this.showErrors = false,
    this.status = TrainingWizardStatus.editing,
    this.failure,
    this.plan,
  });

  /// Retoma el borrador guardado (si hay) con los datos básicos ya
  /// conocidos. «Cuéntanos de ti» se salta si esos datos ya estaban.
  factory TrainingWizardState.resume(
    OnboardingProgress progress, {
    required DateTime today,
  }) {
    final profile = progress.basicProfile;
    final skipped = WizardFlow.skippable(
      hasTrainingData: profile.hasTrainingData,
    );
    final draft = progress.draft ?? const TrainingDraft();
    var step = draft.step == WizardStep.summary ? WizardStep.goal : draft.step;
    if (skipped.contains(step)) step = WizardFlow.next(step, skipped)!;
    final state = TrainingWizardState(
      today: today,
      step: step,
      draft: draft.copyWith(step: step),
      skipped: skipped,
      level: profile.level,
      weight: profile.weightKg == null ? '' : _formatNumber(profile.weightKg!),
      height: profile.heightCm?.toString() ?? '',
      birthDate: profile.birthDate == null
          ? ''
          : _formatDate(profile.birthDate!),
    );
    return state.copyWith(openSection: () => state.nextIncomplete(null));
  }

  static String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String _formatNumber(double v) => v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : v.toString().replaceAll('.', ',');

  final DateTime today;
  final WizardStep step;

  /// Respuestas (se conservan al volver atrás).
  final TrainingDraft draft;

  /// Pasos que no se muestran.
  final Set<WizardStep> skipped;

  // Respuestas de «Cuéntanos de ti» tal como se escriben.
  final SportLevel? level;
  final String weight;
  final String height;
  final String birthDate;
  final AboutYouSection? openSection;

  final List<TrainingGoal> goals;
  final bool goalsLoading;
  final Failure? goalsFailure;
  final bool showErrors;
  final TrainingWizardStatus status;

  /// Fallo al guardar («No pudimos guardar tu avance»).
  final Failure? failure;
  final TrainingPlanSummary? plan;

  List<WizardStep> get visibleSteps => WizardFlow.visible(skipped);
  int get pageCount => visibleSteps.length;
  int get pageIndex => visibleSteps.indexOf(step);

  WizardStep? get previousStep =>
      step == WizardStep.summary ? null : WizardFlow.previous(step, skipped);

  bool get isBusy =>
      status == TrainingWizardStatus.saving ||
      status == TrainingWizardStatus.creatingPlan;

  // ── Validación ──────────────────────────────────────────────────────────
  OnboardingError? get goalError =>
      showErrors ? OnboardingValidators.goal(draft) : null;
  OnboardingError? get levelError =>
      showErrors ? OnboardingValidators.choice(level) : null;
  OnboardingError? get weightError =>
      showErrors ? OnboardingValidators.weight(weight) : null;
  OnboardingError? get heightError =>
      showErrors ? OnboardingValidators.height(height) : null;
  OnboardingError? get birthDateError =>
      showErrors ? OnboardingValidators.birthDate(birthDate, now: today) : null;
  OnboardingError? get daysError =>
      showErrors ? OnboardingValidators.days(draft.days) : null;

  bool _sectionValid(AboutYouSection s) => switch (s) {
    AboutYouSection.level => OnboardingValidators.choice(level) == null,
    AboutYouSection.weightHeight =>
      OnboardingValidators.weight(weight) == null &&
          OnboardingValidators.height(height) == null,
    AboutYouSection.birthDate =>
      OnboardingValidators.birthDate(birthDate, now: today) == null,
  };

  bool sectionHasError(AboutYouSection s) => showErrors && !_sectionValid(s);

  AboutYouSection? get firstInvalidSection {
    for (final s in AboutYouSection.values) {
      if (!_sectionValid(s)) return s;
    }
    return null;
  }

  /// Primera sección incompleta después de [after] (o desde el inicio).
  AboutYouSection? nextIncomplete(AboutYouSection? after) {
    final start = after == null ? 0 : after.index + 1;
    for (final s in AboutYouSection.values.skip(start)) {
      if (!_sectionValid(s)) return s;
    }
    return null;
  }

  bool get isStepValid => switch (step) {
    WizardStep.goal => OnboardingValidators.goal(draft) == null,
    WizardStep.aboutYou => AboutYouSection.values.every(_sectionValid),
    WizardStep.availability => OnboardingValidators.days(draft.days) == null,
    WizardStep.summary => true,
  };

  BasicProfile get aboutYouProfile => BasicProfile(
    level: level,
    weightKg: OnboardingValidators.parseWeight(weight),
    heightCm: OnboardingValidators.parseHeight(height),
    birthDate: OnboardingValidators.parseDate(birthDate),
  );

  TrainingWizardState copyWith({
    WizardStep? step,
    TrainingDraft? draft,
    SportLevel? level,
    String? weight,
    String? height,
    String? birthDate,
    AboutYouSection? Function()? openSection,
    List<TrainingGoal>? goals,
    bool? goalsLoading,
    Failure? Function()? goalsFailure,
    bool? showErrors,
    TrainingWizardStatus? status,
    Failure? Function()? failure,
    TrainingPlanSummary? Function()? plan,
  }) => TrainingWizardState(
    today: today,
    step: step ?? this.step,
    draft: draft ?? this.draft,
    skipped: skipped,
    level: level ?? this.level,
    weight: weight ?? this.weight,
    height: height ?? this.height,
    birthDate: birthDate ?? this.birthDate,
    openSection: openSection != null ? openSection() : this.openSection,
    goals: goals ?? this.goals,
    goalsLoading: goalsLoading ?? this.goalsLoading,
    goalsFailure: goalsFailure != null ? goalsFailure() : this.goalsFailure,
    showErrors: showErrors ?? this.showErrors,
    status: status ?? this.status,
    failure: failure != null ? failure() : this.failure,
    plan: plan != null ? plan() : this.plan,
  );
}
