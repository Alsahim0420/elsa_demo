import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../domain/entities/basic_profile.dart';
import '../../../domain/entities/onboarding_progress.dart';
import '../../../domain/entities/training.dart';
import '../../../domain/usecases/create_training_plan.dart';
import '../../../domain/usecases/list_training_goals.dart';
import '../../../domain/usecases/save_basic_profile.dart';
import '../../../domain/usecases/save_training_draft.dart';
import '../../../domain/usecases/watch_onboarding.dart';
import '../../../domain/validators/onboarding_validators.dart';
import '../../../domain/validators/wizard_flow.dart';

part 'training_wizard_event.dart';
part 'training_wizard_state.dart';

/// Asistente «Preparar el entreno»: un solo estado con el paso actual y las
/// respuestas. Avanza validando el paso, vuelve sin perder respuestas, salta
/// «Cuéntanos de ti» si esos datos ya estaban y guarda un borrador en cada
/// paso para retomarlo (también al cerrar con la X).
class TrainingWizardBloc
    extends Bloc<TrainingWizardEvent, TrainingWizardState> {
  TrainingWizardBloc({
    required this._listTrainingGoals,
    required this._saveTrainingDraft,
    required this._saveBasicProfile,
    required this._createTrainingPlan,
    required WatchOnboarding watchOnboarding,
    DateTime Function() now = DateTime.now,
  }) : super(
         TrainingWizardState.resume(
           watchOnboarding.current ?? const OnboardingProgress(),
           today: now(),
         ),
       ) {
    on<TrainingWizardStarted>(_onStarted);
    on<TrainingWizardSportChanged>(_onSportChanged);
    on<TrainingWizardIntentChanged>(_onIntentChanged);
    on<TrainingWizardGoalsRetried>((e, emit) => _loadGoals(emit));
    on<TrainingWizardGoalSelected>(
      (e, emit) => emit(
        state.copyWith(
          draft: state.draft.copyWith(
            goalId: () => e.goal.id,
            goalName: () => e.goal.name,
          ),
        ),
      ),
    );
    on<TrainingWizardSectionToggled>(
      (e, emit) => emit(
        state.copyWith(
          openSection: () => state.openSection == e.section ? null : e.section,
        ),
      ),
    );
    on<TrainingWizardSectionDone>(
      (e, emit) => emit(
        state.copyWith(openSection: () => state.nextIncomplete(e.section)),
      ),
    );
    on<TrainingWizardLevelChanged>(
      (e, emit) => emit(state.copyWith(level: e.level)),
    );
    // Con las reglas y las ruedas se ajusta en varios toques: la sección
    // sigue abierta aunque el valor ya sea válido, hasta pulsar «Listo».
    on<TrainingWizardWeightChanged>(
      (e, emit) => emit(
        state.copyWith(
          weight: e.text,
          openSection: () => AboutYouSection.weightHeight,
        ),
      ),
    );
    on<TrainingWizardHeightChanged>(
      (e, emit) => emit(
        state.copyWith(
          height: e.text,
          openSection: () => AboutYouSection.weightHeight,
        ),
      ),
    );
    on<TrainingWizardBirthDateChanged>(
      (e, emit) => emit(
        state.copyWith(
          birthDate: e.text,
          openSection: () => AboutYouSection.birthDate,
        ),
      ),
    );
    on<TrainingWizardDayToggled>(_onDayToggled);
    on<TrainingWizardWarmUpChanged>(
      (e, emit) => emit(
        state.copyWith(draft: state.draft.copyWith(warmUpMinutes: e.minutes)),
      ),
    );
    on<TrainingWizardNextPressed>(_onNext);
    on<TrainingWizardBackPressed>(_onBack);
    on<TrainingWizardClosed>(_onClosed);
  }

  final ListTrainingGoals _listTrainingGoals;
  final SaveTrainingDraft _saveTrainingDraft;
  final SaveBasicProfile _saveBasicProfile;
  final CreateTrainingPlan _createTrainingPlan;

  /// Si se retoma con una intención elegida, carga sus objetivos.
  Future<void> _onStarted(
    TrainingWizardStarted e,
    Emitter<TrainingWizardState> emit,
  ) async {
    if (state.draft.intent != null) await _loadGoals(emit);
  }

  Future<void> _onSportChanged(
    TrainingWizardSportChanged e,
    Emitter<TrainingWizardState> emit,
  ) async {
    if (e.sport == state.draft.sport) return;
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          sport: e.sport,
          goalId: () => null,
          goalName: () => null,
        ),
        goals: const [],
      ),
    );
    if (state.draft.intent != null) await _loadGoals(emit);
  }

  Future<void> _onIntentChanged(
    TrainingWizardIntentChanged e,
    Emitter<TrainingWizardState> emit,
  ) async {
    if (e.intent == state.draft.intent) return;
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          intent: () => e.intent,
          goalId: () => null,
          goalName: () => null,
        ),
        goals: const [],
      ),
    );
    await _loadGoals(emit);
  }

  Future<void> _loadGoals(Emitter<TrainingWizardState> emit) async {
    final intent = state.draft.intent;
    if (intent == null) return;
    final sport = state.draft.sport;
    emit(state.copyWith(goalsLoading: true, goalsFailure: () => null));
    final result = await _listTrainingGoals(
      ListTrainingGoalsParams(sport, intent),
    );
    // Si la persona cambió de opción mientras cargaba, se ignora.
    if (state.draft.intent != intent || state.draft.sport != sport) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(goals: value, goalsLoading: false),
      Err(:final failure) => state.copyWith(
        goalsLoading: false,
        goalsFailure: () => failure,
      ),
    });
  }

  void _onDayToggled(
    TrainingWizardDayToggled e,
    Emitter<TrainingWizardState> emit,
  ) {
    final days = {...state.draft.days};
    if (!days.remove(e.day)) days.add(e.day);
    emit(state.copyWith(draft: state.draft.copyWith(days: days)));
  }

  Future<void> _onNext(
    TrainingWizardNextPressed e,
    Emitter<TrainingWizardState> emit,
  ) async {
    if (state.isBusy) return;
    if (state.step == WizardStep.summary) {
      emit(state.copyWith(status: TrainingWizardStatus.finished));
      return;
    }
    emit(state.copyWith(showErrors: true, failure: () => null));
    if (!state.isStepValid) {
      if (state.step == WizardStep.aboutYou) {
        emit(state.copyWith(openSection: () => state.firstInvalidSection));
      }
      return;
    }

    if (state.step == WizardStep.availability) {
      await _createPlan(emit);
      return;
    }

    emit(state.copyWith(status: TrainingWizardStatus.saving));
    if (state.step == WizardStep.aboutYou) {
      final saved = await _saveBasicProfile(state.aboutYouProfile);
      if (saved is Err<OnboardingProgress>) {
        emit(_failed(saved.failure));
        return;
      }
    }
    final next = WizardFlow.next(state.step, state.skipped)!;
    final result = await _saveTrainingDraft(state.draft.copyWith(step: next));
    emit(switch (result) {
      Ok() => state.copyWith(
        step: next,
        draft: state.draft.copyWith(step: next),
        status: TrainingWizardStatus.editing,
        showErrors: false,
      ),
      Err(:final failure) => _failed(failure),
    });
  }

  /// Pasa al resumen con «Estamos armando tu plan…» mientras se crea. Si
  /// falla, vuelve a disponibilidad con «No pudimos guardar tu avance».
  Future<void> _createPlan(Emitter<TrainingWizardState> emit) async {
    final draft = state.draft;
    emit(
      state.copyWith(
        step: WizardStep.summary,
        status: TrainingWizardStatus.creatingPlan,
        showErrors: false,
      ),
    );
    final result = await _createTrainingPlan(draft);
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        draft: draft.copyWith(step: WizardStep.summary),
        plan: () => value,
        status: TrainingWizardStatus.editing,
      ),
      Err(:final failure) => state.copyWith(
        step: WizardStep.availability,
        status: TrainingWizardStatus.editing,
        failure: () => failure,
      ),
    });
  }

  TrainingWizardState _failed(Failure failure) => state.copyWith(
    status: TrainingWizardStatus.editing,
    failure: () => failure,
  );

  void _onBack(TrainingWizardBackPressed e, Emitter<TrainingWizardState> emit) {
    final previous = state.previousStep;
    if (previous == null || state.isBusy) return;
    emit(
      state.copyWith(
        step: previous,
        draft: state.draft.copyWith(step: previous),
        showErrors: false,
        failure: () => null,
      ),
    );
  }

  /// La X guarda el borrador en el paso actual para retomarlo. Con el plan
  /// ya creado no hay nada que guardar.
  Future<void> _onClosed(
    TrainingWizardClosed e,
    Emitter<TrainingWizardState> emit,
  ) async {
    if (state.plan != null ||
        state.status == TrainingWizardStatus.finished ||
        state.status == TrainingWizardStatus.creatingPlan) {
      return;
    }
    await _saveTrainingDraft(state.draft.copyWith(step: state.step));
  }
}
