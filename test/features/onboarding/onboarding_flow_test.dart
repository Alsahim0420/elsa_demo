import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/auth/presentation/pages/login_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/basic_profile.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/health_permission.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';
import 'onboarding_test_helpers.dart';

const s = AppStringsEs();

/// Cuenta de Google del simulador.
const _googleUser = 'u-google';

const _plan = TrainingPlanSummaryModel(
  goalName: 'Mantener la forma',
  daysPerWeek: 4,
  weeklyHours: 6,
  initialFtpWatts: 200,
);

const _garmin = {Integration.garmin: ConnectionStatus.connected};

void main() {
  late OnboardingWorld world;

  setUp(() async {
    world = OnboardingWorld();
    await world.restart();
  });

  Future<void> wait(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    // Termina el cambio de página (el PageView ignora toques mientras anima).
    await settle(tester);
  }

  /// Arranca la app y entra con Google (cuenta nueva en el simulador).
  Future<void> launchAndSignIn(WidgetTester tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(const ElsaApp(useGoogleFonts: false));
    await settle(tester);
    expect(find.byType(LoginPage), findsOneWidget);
    await tester.tap(find.text(s.continueWithGoogle));
    await wait(tester);
  }

  /// «Cierra la app»: desmonta todo y vuelve a crear las dependencias,
  /// conservando lo guardado en el equipo y en el servidor simulado.
  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    // Cerrar los blocs necesita el reloj real.
    await tester.runAsync(world.restart);
  }

  Finder toggleOf(String integration) => find.descendant(
    of: find.widgetWithText(ElsaDeviceRow, integration),
    matching: find.byType(ElsaToggle),
  );

  Finder counter(String text) => find.descendant(
    of: find.byType(ElsaGettingStartedCard),
    matching: find.text(text),
  );

  /// «−» o «+» del selector con regla de [label].
  Finder pickerButton(String label, IconData icon) => find.descendant(
    of: find.ancestor(
      of: find.text(label.toUpperCase()),
      matching: find.byType(ElsaRulerPicker),
    ),
    matching: find.byIcon(icon),
  );

  Finder inPage(String text) => find.descendant(
    of: find.byType(OnboardingPage),
    matching: find.text(text),
  );

  /// Deja guardado en el equipo el progreso de la cuenta de Google.
  Future<void> saveProgress(
    WidgetTester tester,
    OnboardingProgressModel progress,
  ) => tester.runAsync(() => world.local.write(_googleUser, progress));

  /// «Saltar» en el asistente y en «Completa tus datos».
  Future<void> skipToDevices(WidgetTester tester) async {
    await tester.tap(find.text(s.onboardingSkip));
    await wait(tester);
    expect(find.text(s.stepCompleteProfile), findsOneWidget);
    await tester.tap(find.text(s.onboardingSkip));
    await wait(tester);
    expect(find.text('ÚLTIMO PASO'), findsOneWidget);
  }

  testWidgets('cuenta nueva: un paso por página (asistente, datos y '
      'dispositivo), Inicio y Primeros pasos', (tester) async {
    await launchAndSignIn(tester);

    // 1 · Página «objetivo»: valida antes de avanzar.
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(HomeShellPage), findsNothing);
    expect(find.text(s.wizardGoalTitle), findsOneWidget);
    expect(find.byIcon(ElsaIcons.caretLeft), findsNothing);
    await tester.tap(find.text(s.continueLabel));
    await settle(tester);
    expect(find.text(s.validationGoalRequired), findsOneWidget);

    await tester.tap(find.text(s.intentRace));
    await settle(tester);
    await tester.tap(find.text('Gran Fondo Bogotá 2027'));
    await tester.tap(find.text(s.continueLabel));
    await wait(tester);
    expect(find.text(s.wizardAboutYouTitle), findsOneWidget);

    // Volver conserva la elección.
    await tester.tap(find.byIcon(ElsaIcons.caretLeft));
    await wait(tester);
    expect(find.text(s.wizardGoalTitle), findsOneWidget);
    await tester.tap(find.text(s.continueLabel));
    await wait(tester);

    // 2 · «Cuéntanos de ti» (cuenta nueva: faltan los datos).
    await tester.tap(find.text(s.continueLabel));
    await settle(tester);
    expect(find.text(s.wizardAboutYouTitle), findsOneWidget);
    // Con errores se abren todas las secciones que faltan.
    expect(find.text(s.done), findsNWidgets(3));
    await tester.tap(find.text(s.levelIntermediate));
    // Peso y estatura con las reglas: parten de 70 kg y 170 cm.
    for (var i = 0; i < 4; i++) {
      await tester.tap(pickerButton(s.weightLabel, ElsaIcons.minus));
      await tester.pump();
    }
    await tester.ensureVisible(pickerButton(s.heightLabel, ElsaIcons.plus));
    for (var i = 0; i < 2; i++) {
      await tester.tap(pickerButton(s.heightLabel, ElsaIcons.plus));
      await tester.pump();
    }
    await settle(tester);
    expect(find.text('68 kg', findRichText: true), findsOneWidget);
    expect(find.text('172 cm', findRichText: true), findsOneWidget);
    // Fecha con las ruedas: parten de 1 de enero de hace 30 años; tocar el
    // año anterior lo elige.
    final year = DateTime.now().year - 31;
    await tester.ensureVisible(find.text('$year'));
    await tester.tap(find.text('$year'));
    await settle(tester);
    await settle(tester);
    expect(find.text('1 de enero de $year'), findsOneWidget);
    await tester.tap(find.text(s.continueLabel));
    await wait(tester);

    // 3 · Disponibilidad.
    expect(find.text(s.wizardAvailabilityTitle), findsOneWidget);
    await tester.tap(find.text(s.save));
    await settle(tester);
    expect(find.text(s.validationDaysRequired), findsOneWidget);
    for (final day in ['L', 'X', 'V', 'S']) {
      await tester.tap(inPage(day));
    }
    await tester.tap(find.text(s.save));
    await wait(tester);

    // 4 · Resumen del plan.
    expect(find.text(s.wizardSummaryTitle), findsOneWidget);
    expect(inPage('Gran Fondo Bogotá 2027'), findsOneWidget);
    expect(inPage('6 h'), findsOneWidget);
    expect(inPage('210 W'), findsOneWidget);
    expect(find.text(s.onboardingSkip), findsNothing);
    await tester.tap(find.text(s.continueLabel));
    await wait(tester);

    // 5 · «Completa tus datos»: solo lo que no pidió el asistente (sexo).
    expect(find.text(s.stepCompleteProfile), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text(s.basicDataSave));
    await settle(tester);
    expect(find.text(s.validationRequired), findsWidgets);
    await tester.tap(find.text(s.sexMale));
    await tester.tap(find.text(s.basicDataSave));
    await wait(tester);

    // Volver lleva a la página anterior con lo guardado.
    expect(find.text('ÚLTIMO PASO'), findsOneWidget);
    await tester.tap(find.byIcon(ElsaIcons.caretLeft));
    await wait(tester);
    expect(find.text(s.stepCompleteProfile), findsOneWidget);
    await tester.tap(find.text(s.basicDataSave));
    await wait(tester);

    // 6 · Último paso: «Sin dispositivo» solo tiene «Después».
    expect(find.text('ÚLTIMO PASO'), findsOneWidget);
    expect(find.text(s.deviceTitle), findsOneWidget);
    expect(find.text(s.integrationAppleHealth), findsOneWidget);
    expect(find.text(s.continueLabel), findsNothing);
    await tester.tap(toggleOf(s.integrationGarmin));
    await settle(tester);
    await tester.tap(find.text(s.continueLabel));
    await wait(tester);

    // 7 · Inicio con la tarjeta desplegada la primera vez: objetivos, datos
    // y dispositivo hechos.
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(HomeShellPage), findsOneWidget);
    expect(find.text(s.gettingStartedTitle), findsOneWidget);
    expect(counter('3/8'), findsOneWidget);

    // 8 · Plegar, cerrar y retomar desde Mi Perfil.
    await tester.tap(find.byIcon(ElsaIcons.caretUp));
    await settle(tester);
    expect(find.text(s.stepNutrition), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(ElsaGettingStartedCard),
        matching: find.byIcon(ElsaIcons.x),
      ),
    );
    await settle(tester);
    expect(find.byType(ElsaGettingStartedCard), findsNothing);

    await tester.tap(find.text(s.navProfile));
    await settle(tester);
    expect(find.text(s.gettingStartedEntryTitle(3, 8)), findsOneWidget);
    await tester.tap(find.text(s.gettingStartedEntryTitle(3, 8)));
    await settle(tester);
    expect(find.byType(ElsaGettingStartedCard), findsOneWidget);
    expect(find.text(s.stepNutrition), findsNothing); // Vuelve plegada.
  });

  testWidgets('al abrir la app vuelve mientras queden pasos, aunque se '
      'hayan saltado; con todo hecho va directo a Inicio', (tester) async {
    await launchAndSignIn(tester);
    expect(find.byType(OnboardingPage), findsOneWidget);

    await closeApp(tester);
    await launchAndSignIn(tester);
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(HomeShellPage), findsNothing);

    await skipToDevices(tester);
    await tester.tap(find.text(s.deviceLater));
    await wait(tester);
    expect(find.byType(HomeShellPage), findsOneWidget);

    // Saltado en la apertura anterior, pero sigue pendiente.
    await closeApp(tester);
    await launchAndSignIn(tester);
    expect(find.byType(OnboardingPage), findsOneWidget);

    await closeApp(tester);
    await saveProgress(
      tester,
      OnboardingProgressModel(
        gettingStartedSeen: true,
        integrations: _garmin,
        plan: _plan,
        basicProfile: BasicProfileModel(
          birthDate: DateTime(1990, 3, 14),
          sex: Sex.female,
          weightKg: 62,
          heightCm: 168,
          level: SportLevel.intermediate,
        ),
      ),
    );
    await launchAndSignIn(tester);
    expect(find.byType(HomeShellPage), findsOneWidget);
    expect(find.byType(OnboardingPage), findsNothing);
    // La tarjeta ya se vio: ahora aparece plegada.
    expect(find.text(s.gettingStartedTitle), findsOneWidget);
    expect(find.text(s.stepNutrition), findsNothing);
  });

  testWidgets('solo se muestran los pasos pendientes: con plan y reloj, '
      'solo «Completa tus datos»', (tester) async {
    await saveProgress(
      tester,
      OnboardingProgressModel(
        integrations: _garmin,
        plan: _plan,
        basicProfile: BasicProfileModel(
          birthDate: DateTime(1990, 3, 14),
          weightKg: 62,
          heightCm: 168,
          level: SportLevel.intermediate,
        ),
      ),
    );
    await launchAndSignIn(tester);
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text(s.stepCompleteProfile), findsOneWidget);
    expect(find.text(s.wizardGoalTitle), findsNothing);
    expect(find.byIcon(ElsaIcons.caretLeft), findsNothing);

    await tester.tap(find.text(s.sexFemale));
    await tester.tap(find.text(s.basicDataSave));
    await wait(tester);
    expect(find.byType(HomeShellPage), findsOneWidget);
  });

  testWidgets('el onboarding se retoma en la página donde quedó; «Saltar» '
      'guarda el avance para Primeros pasos', (tester) async {
    await launchAndSignIn(tester);
    await tester.tap(find.text(s.intentKeepFit));
    await settle(tester);
    await tester.tap(find.text('Ciclo de 12 semanas para mantener tu forma.'));
    await tester.tap(find.text(s.continueLabel));
    await wait(tester);
    expect(find.text(s.wizardAboutYouTitle), findsOneWidget);

    // Cerrar la app y volver: misma página, con la elección guardada.
    await closeApp(tester);
    await launchAndSignIn(tester);
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text(s.wizardAboutYouTitle), findsOneWidget);

    // Saltar → siguiente paso; volver lleva a la página donde estaba.
    await tester.tap(find.text(s.onboardingSkip));
    await wait(tester);
    expect(find.text(s.stepCompleteProfile), findsOneWidget);
    await tester.tap(find.byIcon(ElsaIcons.caretLeft));
    await wait(tester);
    expect(find.text(s.wizardAboutYouTitle), findsOneWidget);
    await skipToDevices(tester);
    await tester.tap(find.text(s.deviceLater));
    await wait(tester);
    expect(find.byType(HomeShellPage), findsOneWidget);

    // Desde Primeros pasos el asistente sigue en «Cuéntanos de ti».
    await tester.tap(find.text(s.stepSeasonGoals));
    await wait(tester);
    expect(find.byType(ElsaModal), findsOneWidget);
    expect(find.text(s.wizardAboutYouTitle), findsOneWidget);
  });

  testWidgets('último paso: error al guardar y permiso negado', (tester) async {
    world.health.result = HealthPermissionStatus.denied;
    await launchAndSignIn(tester);
    await skipToDevices(tester);

    await tester.ensureVisible(toggleOf(s.integrationAppleHealth));
    await settle(tester);
    await tester.tap(toggleOf(s.integrationAppleHealth));
    await settle(tester);
    expect(find.text(s.healthPermissionDenied), findsOneWidget);
    await tester.tap(find.text(s.openSettings));
    await settle(tester);
    expect(world.health.settingsOpened, 1);
    expect(find.text(s.continueLabel), findsNothing);

    world.remote.failSaves = true;
    await tester.tap(find.text(s.deviceLater));
    await wait(tester);
    expect(find.text(s.errorSaveProgress), findsOneWidget);
    expect(find.byType(OnboardingPage), findsOneWidget);

    world.remote.failSaves = false;
    await tester.tap(find.text(s.deviceLater));
    await wait(tester);
    expect(find.byType(HomeShellPage), findsOneWidget);
  });
}
