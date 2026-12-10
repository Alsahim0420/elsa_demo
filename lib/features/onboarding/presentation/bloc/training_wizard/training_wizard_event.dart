part of 'training_wizard_bloc.dart';

sealed class TrainingWizardEvent {
  const TrainingWizardEvent();
}

/// Se abrió el asistente (retoma el borrador si hay).
final class TrainingWizardStarted extends TrainingWizardEvent {
  const TrainingWizardStarted();
}

// ── Paso 1 · objetivo ───────────────────────────────────────────────────
final class TrainingWizardSportChanged extends TrainingWizardEvent {
  const TrainingWizardSportChanged(this.sport);
  final Sport sport;
}

final class TrainingWizardIntentChanged extends TrainingWizardEvent {
  const TrainingWizardIntentChanged(this.intent);
  final TrainingIntent intent;
}

final class TrainingWizardGoalSelected extends TrainingWizardEvent {
  const TrainingWizardGoalSelected(this.goal);
  final TrainingGoal goal;
}

final class TrainingWizardGoalsRetried extends TrainingWizardEvent {
  const TrainingWizardGoalsRetried();
}

// ── Paso 2 · cuéntanos de ti ────────────────────────────────────────────
final class TrainingWizardSectionToggled extends TrainingWizardEvent {
  const TrainingWizardSectionToggled(this.section);
  final AboutYouSection section;
}

/// «Listo» dentro de una sección: la cierra y abre la siguiente que falte.
final class TrainingWizardSectionDone extends TrainingWizardEvent {
  const TrainingWizardSectionDone(this.section);
  final AboutYouSection section;
}

final class TrainingWizardLevelChanged extends TrainingWizardEvent {
  const TrainingWizardLevelChanged(this.level);
  final SportLevel level;
}

final class TrainingWizardWeightChanged extends TrainingWizardEvent {
  const TrainingWizardWeightChanged(this.text);
  final String text;
}

final class TrainingWizardHeightChanged extends TrainingWizardEvent {
  const TrainingWizardHeightChanged(this.text);
  final String text;
}

final class TrainingWizardBirthDateChanged extends TrainingWizardEvent {
  const TrainingWizardBirthDateChanged(this.text);
  final String text;
}

// ── Paso 3 · disponibilidad ─────────────────────────────────────────────
final class TrainingWizardDayToggled extends TrainingWizardEvent {
  const TrainingWizardDayToggled(this.day);
  final Weekday day;
}

final class TrainingWizardWarmUpChanged extends TrainingWizardEvent {
  const TrainingWizardWarmUpChanged(this.minutes);
  final int minutes;
}

// ── Navegación ──────────────────────────────────────────────────────────
/// «Continuar», «Guardar» o «Empezar a entrenar» según el paso.
final class TrainingWizardNextPressed extends TrainingWizardEvent {
  const TrainingWizardNextPressed();
}

final class TrainingWizardBackPressed extends TrainingWizardEvent {
  const TrainingWizardBackPressed();
}

/// X: guarda el borrador y cierra.
final class TrainingWizardClosed extends TrainingWizardEvent {
  const TrainingWizardClosed();
}
