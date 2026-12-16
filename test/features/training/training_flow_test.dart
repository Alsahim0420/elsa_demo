import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/app/router/app_routes.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/presentation/pages/session_detail_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/basic_profile.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/training/data/datasources/fake_training_remote_data_source.dart';
import 'package:app_elsa_360/features/training/presentation/pages/training_tab.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';

const s = AppStringsEs();

void main() {
  late InMemoryOnboardingLocalDataSource local;
  late FakeGoalsRemoteDataSource goals;
  late FakeTrainingRemoteDataSource training;

  Future<void> setUpWorld({
    String? activeGoalId = 'g-medellin',
    bool hasDevice = true,
  }) async {
    local = InMemoryOnboardingLocalDataSource();
    goals = FakeGoalsRemoteDataSource(
      latency: Duration.zero,
      activeGoalId: activeGoalId,
    );
    training = FakeTrainingRemoteDataSource(
      latency: Duration.zero,
      hasDevice: hasDevice,
    );
    await initTestDependencies(
      billingRemote: FakeBillingRemoteDataSource(
        latency: Duration.zero,
        scenario: BillingScenario.proAnnual,
      ),
      onboardingLocal: local,
      goalsRemote: goals,
      trainingRemote: training,
    );
  }

  /// Sin `pumpAndSettle`: los esqueletos del feed se animan sin fin.
  Future<void> wait(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await wait(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text).last);

  final doneBadge = find.descendant(
    of: find.byType(ElsaBadge),
    matching: find.text(s.sessionDone),
  );

  Finder chip(String label) => find.descendant(
    of: find.byType(ElsaChipTabs<TrainingSection>),
    matching: find.text(label),
  );

  /// Teléfono (390 × 844 por defecto); cuenta con el onboarding hecho.
  Future<void> signIn(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(
      () => local.write(
        'u-google',
        OnboardingProgressModel(
          gettingStartedSeen: true,
          integrations: const {Integration.garmin: ConnectionStatus.connected},
          plan: const TrainingPlanSummaryModel(
            goalName: 'Mantener la forma',
            daysPerWeek: 4,
            weeklyHours: 6,
            initialFtpWatts: 200,
          ),
          basicProfile: BasicProfileModel(
            birthDate: DateTime(1990, 3, 14),
            sex: Sex.female,
            weightKg: 62,
            heightCm: 168,
            level: SportLevel.intermediate,
          ),
        ),
      ),
    );
    await tester.pumpWidget(const ElsaApp(useGoogleFonts: false));
    await settle(tester);
    await tester.tap(find.text(s.continueWithGoogle));
    await wait(tester);
    expect(find.byType(HomeShellPage), findsOneWidget);
  }

  testWidgets('Entreno: Hoy, Semana, completar la sesión y verla en Hoy, '
      'Semana e Inicio', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    final week = (await tester.runAsync(goals.fetchWeekSessions))!;
    final total = week.fold<int>(0, (sum, x) => sum + x.minutes);

    await tapText(tester, s.navTraining);
    expect(find.byType(TrainingTab), findsOneWidget);
    expect(find.text(s.trainingTitle), findsOneWidget);
    expect(find.text(s.performanceTitle), findsOneWidget);
    expect(find.text(s.readinessOptimal), findsWidgets);
    expect(find.text(s.acwrRampUp(0.59, 0)), findsOneWidget);
    expect(find.text(s.todayPlanTitle), findsOneWidget);
    expect(find.text('Tempo en bici'), findsOneWidget);
    expect(find.text(s.todaySessionDetail(60, 3)), findsOneWidget);
    expect(doneBadge, findsNothing);

    // Carrusel: la tarjeta de recuperación con el dispositivo.
    await tester.tap(find.byType(ElsaPageIndicator));
    await wait(tester);
    final dots = find.descendant(
      of: find.byType(ElsaPageIndicator),
      matching: find.byType(GestureDetector),
    );
    await tester.tap(dots.last);
    await wait(tester);
    expect(find.text(s.recoverySource('HRV', 'Garmin Health')), findsOneWidget);

    // Semana: lo realizado es la sesión hecha (45 min).
    await tap(tester, chip(s.trainingTabWeek));
    expect(find.text(s.volumeTitle), findsOneWidget);
    expect(find.text(s.durationShort(45)), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await wait(tester);
    expect(find.text(s.balanceTitle), findsOneWidget);

    // Hoy → «Ver detalles» → «Marcar como hecha».
    await tester.drag(find.byType(ListView).last, const Offset(0, 1200));
    await wait(tester);
    await tap(tester, chip(s.trainingTabToday));
    await tapText(tester, s.seeDetails);
    expect(find.byType(SessionDetailPage), findsOneWidget);
    await tapText(tester, s.markDone);
    Navigator.of(tester.element(find.byType(SessionDetailPage))).pop();
    await wait(tester);
    // Deja cerrar el aviso «Sesión marcada como hecha».
    await tester.pump(const Duration(seconds: 5));
    await wait(tester);

    // Hoy, Semana e Inicio cambian sin recargar.
    expect(doneBadge, findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, 1200));
    await wait(tester);
    await tap(tester, chip(s.trainingTabWeek));
    expect(find.text(s.durationShort(105)), findsOneWidget);
    await tapText(tester, s.navHome);
    expect(find.text(s.homeWeekProgress(105 / total)), findsOneWidget);
  });

  testWidgets('el calendario de la barra superior abre Entreno · Semana y '
      'los chips sin hacer dicen «Muy pronto»', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester, size: const Size(360, 640));

    await tester.tap(find.bySemanticsLabel(s.homeCalendar));
    await wait(tester);
    expect(find.text(s.volumeTitle), findsOneWidget);

    // Tema claro y teléfono pequeño: todo Semana sin desbordes.
    await tester.tap(find.byType(ElsaThemeToggle));
    await wait(tester);
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await wait(tester);
    }
    expect(find.text(s.trendTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView).last, const Offset(0, 4000));
    await wait(tester);

    await tap(tester, chip(s.trainingTabNutrition));
    expect(find.text(s.homeSoonTitle), findsOneWidget);
  });

  testWidgets('sin plan: «Quiero mi plan de entrenamiento» y Semana sin '
      'datos', (tester) async {
    await tester.runAsync(() => setUpWorld(activeGoalId: null));
    await signIn(tester);
    await tapText(tester, s.navTraining);

    expect(find.text(s.noPlanTitle), findsOneWidget);
    expect(find.text(s.wantTrainingPlan), findsOneWidget);
    expect(find.text(s.allWeek), findsNothing);

    await tap(tester, chip(s.trainingTabWeek));
    expect(find.text(s.noWeekData), findsOneWidget);
    expect(find.text(s.generatePlan), findsOneWidget);
  });

  testWidgets('sin dispositivo: «Completa tus métricas» se valida y guarda', (
    tester,
  ) async {
    await tester.runAsync(() => setUpWorld(hasDevice: false));
    await signIn(tester, size: const Size(360, 640));
    await tapText(tester, s.navTraining);

    final dots = find.descendant(
      of: find.byType(ElsaPageIndicator),
      matching: find.byType(GestureDetector),
    );
    await tester.tap(dots.last);
    await wait(tester);
    expect(find.text(s.recoveryFormTitle), findsOneWidget);

    await tapText(tester, s.save);
    expect(find.text(s.validationRequired), findsNWidgets(3));

    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), '7,5');
    await tester.enterText(fields.at(1), '52');
    await tester.enterText(fields.at(2), '60');
    await wait(tester);
    await tapText(tester, s.save);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(s.recoveryFormTitle), findsNothing);
    expect(
      find.text(s.recoverySource('HRV', s.recoveryManual)),
      findsOneWidget,
    );
    // Deja cerrar el aviso.
    await tester.pump(const Duration(seconds: 5));
  });
}
