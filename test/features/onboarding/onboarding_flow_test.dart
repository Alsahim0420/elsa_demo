import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/auth/presentation/pages/login_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_page.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/health_permission.dart';
import 'package:app_elsa_360/features/onboarding/presentation/pages/device_connect_page.dart';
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

  testWidgets('cuenta nueva: dispositivo, datos básicos, asistente y '
      'Primeros pasos', (tester) async {
    await launchAndSignIn(tester);

    // 1 · Pantalla de dispositivo: «Sin dispositivo» solo tiene «Después».
    expect(find.byType(DeviceConnectPage), findsOneWidget);
    expect(find.text('ÚLTIMO PASO'), findsOneWidget);
    expect(find.text(s.deviceTitle), findsOneWidget);
    expect(find.text(s.deviceSubtitle), findsOneWidget);
    expect(find.text(s.integrationAppleHealth), findsOneWidget);
    expect(find.text(s.continueLabel), findsNothing);

    // «Con dispositivo»: aparece «Continuar».
    await tester.tap(toggleOf(s.integrationGarmin));
    await settle(tester);
    expect(find.text(s.continueLabel), findsOneWidget);
    await tester.tap(find.text(s.continueLabel));
    await wait(tester);

    // 2 · Inicio con la tarjeta desplegada la primera vez.
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text(s.gettingStartedTitle), findsOneWidget);
    expect(counter('1/8'), findsOneWidget); // Dispositivo conectado.
    for (final label in [
      s.stepCompleteProfile,
      s.stepSyncDevices,
      s.stepSeasonGoals,
      s.stepNutrition,
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    // 3 · Puerta de datos básicos: pide todo lo que falta.
    await tester.tap(find.text(s.stepCompleteProfile));
    await wait(tester);
    expect(find.text(s.basicDataTitle), findsOneWidget);
    expect(find.text('DATOS BÁSICOS'), findsOneWidget);

    await tester.tap(find.text(s.basicDataSave));
    await settle(tester);
    expect(find.text(s.validationRequired), findsWidgets);

    await tester.enterText(textField(0), '14032012');
    await tester.tap(find.text(s.sexMale));
    await tester.enterText(textField(1), '68');
    await tester.enterText(textField(2), '172');
    await tester.tap(find.text(s.levelIntermediate));
    await settle(tester);
    expect(find.text('14/03/2012'), findsOneWidget); // Máscara DD/MM/AAAA.
    await tester.tap(find.text(s.basicDataSave));
    await settle(tester);
    expect(find.text(s.validationTooYoung(16)), findsOneWidget);

    await tester.enterText(textField(0), '14031990');
    await tester.tap(find.text(s.basicDataSave));
    await wait(tester);
    expect(find.text(s.basicDataTitle), findsNothing);
    expect(counter('2/8'), findsOneWidget);

    // 4 · Asistente desde «Define tus objetivos de temporada».
    await tester.tap(find.text(s.stepSeasonGoals));
    await wait(tester);
    expect(find.text(s.wizardGoalTitle), findsOneWidget);

    await tester.tap(find.text(s.continueLabel));
    await settle(tester);
    expect(find.text(s.validationGoalRequired), findsOneWidget);

    await tester.tap(find.text(s.intentRace));
    await settle(tester);
    await tester.tap(find.text('Gran Fondo Bogotá 2027'));
    await tester.tap(find.text(s.continueLabel));
    await wait(tester);

    // Los datos ya están (se guardaron en la puerta): salta al paso 3.
    expect(find.text(s.wizardAboutYouTitle), findsNothing);
    expect(find.text(s.wizardAvailabilityTitle), findsOneWidget);
    await tester.tap(find.text(s.save));
    await settle(tester);
    expect(find.text(s.validationDaysRequired), findsOneWidget);

    for (final day in ['L', 'X', 'V', 'S']) {
      await tester.tap(
        find.descendant(of: find.byType(ElsaModal), matching: find.text(day)),
      );
    }
    await tester.tap(find.text(s.save));
    await wait(tester);

    expect(find.text(s.wizardSummaryTitle), findsOneWidget);
    expect(find.text('Gran Fondo Bogotá 2027'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('6 h'), findsOneWidget);
    expect(find.text('210 W'), findsOneWidget);
    await tester.tap(find.text(s.startTraining));
    await wait(tester);
    expect(find.text(s.wizardSummaryTitle), findsNothing);
    expect(counter('3/8'), findsOneWidget);

    // 5 · Plegar, cerrar y retomar desde Mi Perfil.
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
    expect(find.text(s.gettingStartedEntryBody), findsOneWidget);
    await tester.tap(find.text(s.gettingStartedEntryTitle(3, 8)));
    await settle(tester);
    expect(find.byType(ElsaGettingStartedCard), findsOneWidget);
    expect(find.text(s.stepNutrition), findsNothing); // Vuelve plegada.
  });

  testWidgets('redirección: cerrar la app a mitad vuelve a la pantalla de '
      'dispositivo; terminada, va directo a Inicio', (tester) async {
    await launchAndSignIn(tester);
    expect(find.byType(DeviceConnectPage), findsOneWidget);

    await closeApp(tester);
    await launchAndSignIn(tester);
    expect(find.byType(DeviceConnectPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);

    await tester.tap(find.text(s.deviceLater));
    await wait(tester);
    expect(find.byType(HomePage), findsOneWidget);

    await closeApp(tester);
    await launchAndSignIn(tester);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(DeviceConnectPage), findsNothing);
    // La tarjeta ya se vio: ahora aparece plegada.
    expect(find.text(s.gettingStartedTitle), findsOneWidget);
    expect(find.text(s.stepNutrition), findsNothing);
  });

  testWidgets('el asistente se retoma en el último paso tras cerrar la app', (
    tester,
  ) async {
    await launchAndSignIn(tester);
    await tester.tap(find.text(s.deviceLater));
    await wait(tester);
    // Primera vez en Inicio: la tarjeta viene desplegada.
    await tester.tap(find.text(s.stepSeasonGoals));
    await wait(tester);
    await tester.tap(find.text(s.intentKeepFit));
    await settle(tester);
    await tester.tap(find.text('Ciclo de 12 semanas para mantener tu forma.'));
    await tester.tap(find.text(s.continueLabel));
    await wait(tester);
    expect(find.text(s.wizardAboutYouTitle), findsOneWidget);

    // Volver atrás conserva la elección.
    await tester.tap(find.byIcon(ElsaIcons.caretLeft));
    await settle(tester);
    expect(find.text(s.wizardGoalTitle), findsOneWidget);
    await tester.tap(find.text(s.continueLabel));
    await wait(tester);
    expect(find.text(s.wizardAboutYouTitle), findsOneWidget);

    // La X guarda el borrador.
    await tester.tap(
      find.descendant(
        of: find.byType(ElsaModal),
        matching: find.byIcon(ElsaIcons.x),
      ),
    );
    await wait(tester);
    expect(find.byType(ElsaModal), findsNothing);

    await closeApp(tester);
    await launchAndSignIn(tester);
    expect(find.byType(HomePage), findsOneWidget);
    await tester.tap(find.byIcon(ElsaIcons.caretDown));
    await settle(tester);
    await tester.tap(find.text(s.stepSeasonGoals));
    await wait(tester);
    expect(find.text(s.wizardAboutYouTitle), findsOneWidget);
  });

  testWidgets('pantalla de dispositivo: error al guardar y permiso negado', (
    tester,
  ) async {
    world.health.result = HealthPermissionStatus.denied;
    await launchAndSignIn(tester);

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
    expect(find.byType(DeviceConnectPage), findsOneWidget);

    world.remote.failSaves = false;
    await tester.tap(find.text(s.deviceLater));
    await wait(tester);
    expect(find.byType(HomePage), findsOneWidget);
  });
}
