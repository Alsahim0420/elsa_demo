import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/app/router/app_routes.dart';
import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/auth/presentation/pages/account_deactivated_page.dart';
import 'package:app_elsa_360/features/auth/presentation/pages/login_page.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/presentation/pages/race_plan_setup_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:app_elsa_360/features/profile/domain/repositories/profile_repository.dart';
import 'package:app_elsa_360/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:app_elsa_360/features/profile/presentation/pages/zones_page.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';

const s = AppStringsEs();

/// Mi Perfil en la app completa (`ElsaApp`) a tamaño de teléfono, con la
/// cuenta de Laura (Google) y el onboarding hecho. Sin `pumpAndSettle`: los
/// esqueletos de «Mis objetivos» y «Mi plan» se animan sin fin.
void main() {
  late InMemoryOnboardingLocalDataSource local;

  Future<void> setUpWorld() async {
    local = InMemoryOnboardingLocalDataSource();
    await initTestDependencies(
      billingRemote: FakeBillingRemoteDataSource(
        latency: Duration.zero,
        scenario: BillingScenario.proAnnual,
      ),
      onboardingLocal: local,
      goalsRemote: FakeGoalsRemoteDataSource(
        latency: Duration.zero,
        activeGoalId: 'g-medellin',
      ),
    );
  }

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

  /// Deja cerrar el aviso emergente (no queda ningún temporizador).
  Future<void> dismissToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await wait(tester);
  }

  /// El campo de texto con ese label (se ve en mayúsculas).
  Finder field(String label) => find.descendant(
    of: find.ancestor(
      of: find.text(label.toUpperCase()),
      matching: find.byType(ElsaTextField),
    ),
    matching: find.byType(TextField),
  );

  Future<void> type(
    WidgetTester tester,
    String label,
    String text, {
    int index = 0,
  }) async {
    final f = field(label).at(index);
    await tester.ensureVisible(f);
    await tester.enterText(f, text);
    await tester.pump();
  }

  Profile profile() => sl<ProfileRepository>().current!;

  /// Botón volver de la `TitleBar` de la pantalla de arriba.
  final backButton = find
      .descendant(
        of: find.byType(ElsaTitleBar),
        matching: find.byType(ElsaIconButton),
      )
      .first;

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

  Future<void> openEditProfile(WidgetTester tester) async {
    await tapText(tester, s.navProfile);
    await tapText(tester, s.profileEdit);
    expect(find.byType(EditProfilePage), findsOneWidget);
  }

  testWidgets('Mi Perfil: datos de Laura, estadísticas y comunidad', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await tapText(tester, s.navProfile);

    expect(find.text('Laura Gómez'), findsOneWidget);
    expect(find.text('Medellín, Colombia'), findsOneWidget);
    expect(find.text(s.levelIntermediate), findsOneWidget);
    expect(find.text(s.profileStreak(12)), findsOneWidget);
    expect(find.text('412 km'), findsOneWidget);
    expect(find.text('21 h 30 min'), findsOneWidget);
    await tester.ensureVisible(find.text('Club Ciclístico Sabana'));
    expect(find.text(s.profileClubAdmin), findsNWidgets(2));
  });

  testWidgets('editar el peso en Nutrición: lo usa el plan de carrera', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openEditProfile(tester);
    await tapText(tester, s.profileNutritionTitle);
    expect(find.text(s.toTargetWeight(2)), findsOneWidget);

    await type(tester, s.weightLabel, '20');
    await tapText(tester, s.saveChanges);
    expect(find.text(s.validationWeightRange(30, 250)), findsOneWidget);

    await type(tester, s.weightLabel, '68,5');
    expect(find.text(s.toTargetWeight(8.5)), findsOneWidget);
    await tapText(tester, s.saveChanges);
    expect(find.byType(EditProfilePage), findsOneWidget);
    expect(find.text(s.profilePlanMayChange), findsOneWidget);
    expect(profile().body.weightKg, 68.5);
    await dismissToast(tester);

    // Objetivos lee el peso del perfil.
    Navigator.of(tester.element(find.byType(EditProfilePage))).pushNamed(
      AppRoutes.racePlanSetup,
      arguments: const RacePlanArgs('g-medellin'),
    );
    await wait(tester);
    expect(find.byType(RacePlanSetupPage), findsOneWidget);
    final ruler = tester.widget<ElsaRulerPicker>(find.byType(ElsaRulerPicker));
    expect(ruler.value, 68.5);
  });

  testWidgets('cambiar a millas: Mi Perfil muestra las distancias en mi', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openEditProfile(tester);
    await tapText(tester, s.preferencesTitle);
    await tapText(tester, 'millas');
    await tapText(tester, s.save);
    expect(find.text(s.profileSaved), findsOneWidget);
    expect(profile().preferences.distanceUnit, DistanceUnit.miles);
    expect(profile().body.weightKg, 62, reason: 'el peso sigue en kg');
    await dismissToast(tester);

    Navigator.of(tester.element(find.byType(EditProfilePage))).pop();
    await wait(tester);
    expect(find.text('256 mi'), findsOneWidget);
    expect(find.text('412 km'), findsNothing);
  });

  testWidgets('zonas: ajustar el umbral, salir sin guardar y restablecer', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openEditProfile(tester);
    await tapText(tester, s.trainingZonesTitle);
    expect(find.text(s.zonesThresholdPower(240)), findsOneWidget);
    expect(find.text('Menos de 132 W'), findsOneWidget);
    expect(find.textContaining('Estimadas'), findsOneWidget);

    // Editar sin guardar y volver: pregunta.
    await tapText(tester, s.zonesEdit);
    await type(tester, s.zonesThresholdFieldPower, '250');
    expect(find.text('Menos de 138 W'), findsOneWidget);
    expect(find.text('263 a 300 W'), findsOneWidget);
    await tester.tap(backButton);
    await wait(tester);
    expect(find.text(s.unsavedTitle), findsOneWidget);
    await tapText(tester, s.unsavedKeep);
    expect(find.byType(ZonesPage), findsOneWidget);

    // Ajustar el final de una zona (propuesto) y guardar.
    await type(tester, s.zoneEndLabel('W'), '140');
    expect(find.text('Menos de 141 W'), findsOneWidget);
    await tapText(tester, s.save);
    expect(find.byType(EditProfilePage), findsOneWidget);
    expect(find.text(s.profilePlanMayChange), findsOneWidget);
    final set = profile().zones.of(ProfileSport.cycling, ZoneMetric.power)!;
    expect(set.threshold, 250);
    expect(set.zones.first.to, 140);
    expect(set.source, ZoneSource.custom);
    await dismissToast(tester);

    // Restablecer (con confirmación).
    await tapText(tester, s.trainingZonesTitle);
    expect(find.textContaining('Propias'), findsOneWidget);
    await tapText(tester, s.zonesReset);
    expect(find.text(s.zonesResetTitle), findsOneWidget);
    await tapText(tester, s.zonesResetConfirm);
    expect(find.text(s.zonesResetDone), findsOneWidget);
    expect(find.text(s.zonesThresholdPower(240)), findsOneWidget);
    expect(find.text('Menos de 132 W'), findsOneWidget);
    await dismissToast(tester);

    // Sin cambios, volver no pregunta.
    await tester.tap(backButton);
    await wait(tester);
    expect(find.byType(EditProfilePage), findsOneWidget);
  });

  testWidgets('cerrar sesión vuelve a Entrada', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openEditProfile(tester);
    await tapText(tester, s.menuSignOut);
    expect(find.text(s.signOutMessage), findsOneWidget);
    await tapText(tester, s.signOutConfirm);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('desactivar la cuenta lleva a «Cuenta desactivada»', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openEditProfile(tester);
    await tapText(tester, s.deactivateAccount);
    expect(find.text(s.deactivateTitle), findsOneWidget);
    await tapText(tester, s.deactivateConfirm);
    expect(find.byType(AccountDeactivatedPage), findsOneWidget);
  });

  testWidgets('pantallas del perfil en tema claro y teléfono pequeño, sin '
      'desbordes', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester, size: const Size(360, 640));
    await openEditProfile(tester);
    await tap(tester, find.byType(ElsaThemeToggle));
    expect(
      Theme.of(tester.element(find.byType(EditProfilePage))).brightness,
      Brightness.light,
    );
    for (final title in [
      s.personalDataTitle,
      s.trainingZonesTitle,
      s.preferencesTitle,
      s.profileNutritionTitle,
      s.weeklyAvailabilityTitle,
      s.privacyTitle,
    ]) {
      await tapText(tester, title);
      expect(find.byType(EditProfilePage), findsNothing, reason: title);
      await tester.tap(backButton);
      await wait(tester);
      expect(find.byType(EditProfilePage), findsOneWidget, reason: title);
    }
    Navigator.of(tester.element(find.byType(EditProfilePage))).pop();
    await wait(tester);
    expect(find.text('Laura Gómez'), findsOneWidget);
  });

  testWidgets('Mi Perfil en teléfono pequeño y letra grande: las '
      'actividades recientes no se desbordan', (tester) async {
    await tester.runAsync(setUpWorld);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await signIn(tester, size: const Size(320, 568));
    await tapText(tester, s.navProfile);
    final item = find.byType(ElsaMediaListItem).first;
    await tester.ensureVisible(item);
    await wait(tester);
    expect(find.byType(ElsaMediaListItem), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
