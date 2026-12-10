import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/auth/presentation/pages/login_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_page.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/health_permission.dart';
import 'package:app_elsa_360/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';
import 'onboarding_test_helpers.dart';

const s = AppStringsEs();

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

  Finder inPage(String text) => find.descendant(
    of: find.byType(OnboardingPage),
    matching: find.text(text),
  );

  Future<void> skipToDevices(WidgetTester tester) async {
    await tester.tap(find.text(s.onboardingSkip));
    await wait(tester);
    expect(find.text('ÚLTIMO PASO'), findsOneWidget);
  }

  testWidgets('cuenta nueva: onboarding en páginas, Inicio, datos básicos y '
      'Primeros pasos', (tester) async {
    await launchAndSignIn(tester);

    // 1 · Página «objetivo»: valida antes de avanzar.
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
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
    await tester.enterText(textField(0), '68');
    await tester.enterText(textField(1), '172');
    await tester.enterText(textField(2), '14031990');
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

    // 5 · Último paso: «Sin dispositivo» solo tiene «Después».
    expect(find.text('ÚLTIMO PASO'), findsOneWidget);
    expect(find.text(s.deviceTitle), findsOneWidget);
    expect(find.text(s.integrationAppleHealth), findsOneWidget);
    expect(find.text(s.continueLabel), findsNothing);
    await tester.tap(toggleOf(s.integrationGarmin));
    await settle(tester);
    await tester.tap(find.text(s.continueLabel));
    await wait(tester);

    // 6 · Inicio con la tarjeta desplegada la primera vez.
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text(s.gettingStartedTitle), findsOneWidget);
    // Dispositivo y objetivos; falta el sexo para completar el perfil.
    expect(counter('2/8'), findsOneWidget);

    // 7 · Puerta de datos básicos: pide solo lo que falta.
    await tester.tap(find.text(s.stepCompleteProfile));
    await wait(tester);
    expect(find.text(s.basicDataTitle), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text(s.basicDataSave));
    await settle(tester);
    expect(find.text(s.validationRequired), findsWidgets);
    await tester.tap(find.text(s.sexMale));
    await tester.tap(find.text(s.basicDataSave));
    await wait(tester);
    expect(find.text(s.basicDataTitle), findsNothing);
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

  testWidgets('redirección: cerrar la app a mitad vuelve al onboarding; '
      'terminado, va directo a Inicio', (tester) async {
    await launchAndSignIn(tester);
    expect(find.byType(OnboardingPage), findsOneWidget);

    await closeApp(tester);
    await launchAndSignIn(tester);
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);

    await skipToDevices(tester);
    await tester.tap(find.text(s.deviceLater));
    await wait(tester);
    expect(find.byType(HomePage), findsOneWidget);

    await closeApp(tester);
    await launchAndSignIn(tester);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(OnboardingPage), findsNothing);
    // La tarjeta ya se vio: ahora aparece plegada.
    expect(find.text(s.gettingStartedTitle), findsOneWidget);
    expect(find.text(s.stepNutrition), findsNothing);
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

    // Saltar → último paso; volver lleva a la página donde estaba.
    await skipToDevices(tester);
    await tester.tap(find.byIcon(ElsaIcons.caretLeft));
    await wait(tester);
    expect(find.text(s.wizardAboutYouTitle), findsOneWidget);
    await skipToDevices(tester);
    await tester.tap(find.text(s.deviceLater));
    await wait(tester);
    expect(find.byType(HomePage), findsOneWidget);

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
    expect(find.byType(HomePage), findsOneWidget);
  });
}
