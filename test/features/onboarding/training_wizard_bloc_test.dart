import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/basic_profile.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/onboarding_failure.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/getting_started.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/training.dart';
import 'package:app_elsa_360/features/onboarding/domain/validators/onboarding_validators.dart';
import 'package:app_elsa_360/features/onboarding/presentation/bloc/training_wizard/training_wizard_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'onboarding_test_helpers.dart';

void main() {
  late OnboardingWorld world;

  setUp(() async {
    world = OnboardingWorld();
    await world.restart();
    await world.repository.load('u-nueva');
  });

  /// Crea el asistente y espera a que cargue lo que haga falta.
  Future<TrainingWizardBloc> open() async {
    final bloc = sl<TrainingWizardBloc>()..add(const TrainingWizardStarted());
    await Future<void>.delayed(Duration.zero);
    return bloc;
  }

  /// Elige intención y objetivo (el primero del catálogo).
  Future<void> chooseGoal(TrainingWizardBloc bloc) async {
    final loaded = until(bloc.stream, (s) => s.goals.isNotEmpty);
    bloc.add(const TrainingWizardIntentChanged(TrainingIntent.keepFit));
    final goal = (await loaded).goals.first;
    final selected = until(bloc.stream, (s) => s.draft.goalId == goal.id);
    bloc.add(TrainingWizardGoalSelected(goal));
    await selected;
  }

  Future<TrainingWizardState> next(TrainingWizardBloc bloc) {
    final done = until(
      bloc.stream,
      (s) =>
          s.status == TrainingWizardStatus.editing && s.showErrors == false ||
          s.failure != null ||
          (s.showErrors && !s.isStepValid),
    );
    bloc.add(const TrainingWizardNextPressed());
    return done;
  }

  Future<void> fillAboutYou(TrainingWizardBloc bloc) async {
    bloc
      ..add(const TrainingWizardLevelChanged(SportLevel.intermediate))
      ..add(const TrainingWizardWeightChanged('68'))
      ..add(const TrainingWizardHeightChanged('172'));
    final filled = until(bloc.stream, (s) => s.birthDate == '14/03/1990');
    bloc.add(const TrainingWizardBirthDateChanged('14/03/1990'));
    await filled;
  }

  test('empieza en el objetivo y no avanza sin elegirlo', () async {
    final bloc = await open();
    expect(bloc.state.step, WizardStep.goal);
    expect(bloc.state.pageCount, 4);
    expect(bloc.state.draft.sport, Sport.cycling);
    expect(bloc.state.goalError, isNull); // Sin errores antes del intento.

    final s = await next(bloc);
    expect(s.step, WizardStep.goal);
    expect(s.goalError, OnboardingError.goalRequired);
  });

  test('avanza validando cada paso y guarda el borrador', () async {
    final bloc = await open();
    await chooseGoal(bloc);

    var s = await next(bloc);
    expect(s.step, WizardStep.aboutYou);
    expect(world.repository.current!.draft!.step, WizardStep.aboutYou);
    expect(world.repository.current!.draft!.intent, TrainingIntent.keepFit);

    // Datos incompletos: abre la primera sección con error.
    s = await next(bloc);
    expect(s.step, WizardStep.aboutYou);
    expect(s.levelError, OnboardingError.required);
    expect(s.openSection, AboutYouSection.level);

    await fillAboutYou(bloc);
    s = await next(bloc);
    expect(s.step, WizardStep.availability);
    // El paso 2 guarda también los datos básicos.
    final profile = world.repository.current!.basicProfile;
    expect(profile.level, SportLevel.intermediate);
    expect(profile.weightKg, 68);
    expect(profile.birthDate, DateTime(1990, 3, 14));
  });

  test('volver atrás conserva las respuestas', () async {
    final bloc = await open();
    await chooseGoal(bloc);
    await next(bloc);
    await fillAboutYou(bloc);
    await next(bloc);
    bloc
      ..add(const TrainingWizardDayToggled(Weekday.monday))
      ..add(const TrainingWizardWarmUpChanged(20));

    var back = until(bloc.stream, (s) => s.step == WizardStep.aboutYou);
    bloc.add(const TrainingWizardBackPressed());
    var s = await back;
    expect(s.weight, '68');
    expect(s.level, SportLevel.intermediate);
    expect(s.draft.days, {Weekday.monday});
    expect(s.draft.warmUpMinutes, 20);

    back = until(bloc.stream, (s) => s.step == WizardStep.goal);
    bloc.add(const TrainingWizardBackPressed());
    s = await back;
    expect(s.draft.intent, TrainingIntent.keepFit);
    expect(s.draft.goalId, isNotNull);
    expect(s.previousStep, isNull); // En el primero no hay «atrás».
  });

  test('salta «Cuéntanos de ti» si esos datos ya estaban', () async {
    await world.repository.saveBasicProfile(
      BasicProfile(
        birthDate: DateTime(1990, 3, 14),
        weightKg: 62,
        heightCm: 168,
        level: SportLevel.advanced,
      ),
    );
    final bloc = await open();
    expect(bloc.state.pageCount, 3);
    await chooseGoal(bloc);
    final s = await next(bloc);
    expect(s.step, WizardStep.availability);
    expect(s.pageIndex, 1);
    expect(s.previousStep, WizardStep.goal);
  });

  test('la X guarda el borrador y se retoma tras cerrar la app', () async {
    var bloc = await open();
    await chooseGoal(bloc);
    await next(bloc);
    bloc.add(const TrainingWizardWeightChanged('70'));
    bloc.add(const TrainingWizardClosed());
    await Future<void>.delayed(Duration.zero);
    await bloc.close();

    // «Cerrar la app»: todo se crea de nuevo; queda lo guardado en el equipo.
    await world.restart();
    await world.repository.load('u-nueva');
    bloc = await open();
    expect(bloc.state.step, WizardStep.aboutYou);
    expect(bloc.state.draft.intent, TrainingIntent.keepFit);
    expect(bloc.state.draft.goalId, isNotNull);
    // Los objetivos de la intención se vuelven a cargar.
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.goals, isNotEmpty);
  });

  test('error al crear el plan y luego resumen y fin', () async {
    final bloc = await open();
    await chooseGoal(bloc);
    await next(bloc);
    await fillAboutYou(bloc);
    await next(bloc);

    // Sin días no se puede guardar.
    var s = await next(bloc);
    expect(s.daysError, OnboardingError.daysRequired);

    for (final d in [
      Weekday.monday,
      Weekday.wednesday,
      Weekday.friday,
      Weekday.saturday,
    ]) {
      bloc.add(TrainingWizardDayToggled(d));
    }
    world.remote.failSaves = true;
    final failed = until(bloc.stream, (s) => s.failure != null);
    bloc.add(const TrainingWizardNextPressed());
    s = await failed;
    expect(s.step, WizardStep.availability);
    expect(
      s.failure,
      const OnboardingFailure(OnboardingFailureType.saveFailed),
    );

    world.remote.failSaves = false;
    final created = until(bloc.stream, (s) => s.plan != null);
    bloc.add(const TrainingWizardNextPressed());
    s = await created;
    expect(s.step, WizardStep.summary);
    expect(s.plan!.daysPerWeek, 4);
    expect(s.plan!.weeklyHours, 6);
    expect(s.plan!.initialFtpWatts, 210); // 68 kg × 3,1 W/kg.
    expect(s.previousStep, isNull);

    final finished = until(
      bloc.stream,
      (s) => s.status == TrainingWizardStatus.finished,
    );
    bloc.add(const TrainingWizardNextPressed());
    await finished;
    final progress = world.repository.current!;
    expect(progress.plan, isNotNull);
    expect(progress.draft, isNull);
    expect(progress.completedSteps, contains(GettingStartedStep.seasonGoals));
  });
}
