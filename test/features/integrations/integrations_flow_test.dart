import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/fake_integrations_remote_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/health_data_source.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_connection.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_provider.dart';
import 'package:app_elsa_360/features/integrations/presentation/pages/devices_page.dart';
import 'package:app_elsa_360/features/integrations/presentation/pages/health_permission_page.dart';
import 'package:app_elsa_360/features/live_tracking/data/datasources/live_tracking_remote_data_source.dart';
import 'package:app_elsa_360/features/live_tracking/data/datasources/location_data_source.dart';
import 'package:app_elsa_360/features/live_tracking/presentation/pages/tracking_page.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/basic_profile.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/profile/domain/repositories/profile_repository.dart';
import 'package:app_elsa_360/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';

const s = AppStringsEs();

void main() {
  late InMemoryOnboardingLocalDataSource local;
  late FakeIntegrationsRemoteDataSource remote;

  Future<void> setUpWorld({
    Map<IntegrationProvider, IntegrationStatus>? initial,
    Set<IntegrationProvider>? linkedElsewhere,
    bool healthGranted = true,
    FakeLiveTrackingRemoteDataSource? trackingRemote,
    FakeLocationDataSource? locationData,
  }) async {
    local = InMemoryOnboardingLocalDataSource();
    remote = FakeIntegrationsRemoteDataSource(
      latency: Duration.zero,
      initial: initial,
      linkedElsewhere: linkedElsewhere,
    );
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
      integrationsRemote: remote,
      healthData: FakeHealthDataSource(
        latency: Duration.zero,
        granted: healthGranted,
      ),
      trackingRemote: trackingRemote,
      locationData: locationData,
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

  /// Deja cerrar el aviso de arriba (puede tapar botones).
  Future<void> dismissToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await wait(tester);
  }

  Finder item(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(ElsaDeviceItem));

  Finder inItem(String name, String text) =>
      find.descendant(of: item(name), matching: find.text(text));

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

  /// Mi Perfil → «Editar perfil» → Cuenta · «Dispositivos».
  Future<void> openDevices(WidgetTester tester) async {
    await tapText(tester, s.navProfile);
    await tapText(tester, s.profileEdit);
    await tapText(tester, s.profileDevices);
    expect(find.byType(DevicesPage), findsOneWidget);
  }

  final doneBadge = find.descendant(
    of: find.byType(ElsaBadge),
    matching: find.text(s.sessionDone),
  );

  testWidgets('conectar Strava: vuelta de OAuth, sincroniza y la sesión de '
      'hoy queda hecha en Entreno', (tester) async {
    await tester.runAsync(
      () =>
          setUpWorld(initial: FakeIntegrationsRemoteDataSource.allDisconnected),
    );
    await signIn(tester);
    await openDevices(tester);
    expect(find.text(s.integrationDisconnected), findsNWidgets(6));

    await tap(tester, inItem('Strava', s.integrationConnect));
    // La vuelta de OAuth sincroniza y regresa sola a Dispositivos.
    expect(find.byType(DevicesPage), findsOneWidget);
    expect(inItem('Strava', s.integrationConnected), findsOneWidget);
    expect(inItem('Strava', s.integrationSyncNow), findsOneWidget);
    expect(
      find.textContaining(s.integrationSynced('Strava', 0)),
      findsOneWidget,
    );
    expect(find.textContaining('Última sincronización: hoy'), findsOneWidget);
    await dismissToast(tester);

    // Entreno · Hoy se entera sin recargar.
    Navigator.of(tester.element(find.byType(DevicesPage))).pop();
    await wait(tester);
    Navigator.of(tester.element(find.byType(EditProfilePage))).pop();
    await wait(tester);
    await tapText(tester, s.navTraining);
    expect(find.text(s.todayPlanTitle), findsOneWidget);
    expect(doneBadge, findsOneWidget);
  });

  testWidgets('desconectar pide confirmación', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openDevices(tester);
    expect(inItem('Strava', s.integrationConnected), findsOneWidget);
    expect(inItem('Garmin', s.integrationReconnectRequired), findsOneWidget);
    expect(inItem('Polar', s.integrationError), findsOneWidget);

    await tap(tester, inItem('Strava', s.integrationDisconnect));
    expect(find.text(s.integrationDisconnectTitle('Strava')), findsOneWidget);
    // Cancelar no cambia nada.
    await tapText(tester, s.cancel);
    expect(inItem('Strava', s.integrationConnected), findsOneWidget);

    await tap(tester, inItem('Strava', s.integrationDisconnect));
    await tap(
      tester,
      find.descendant(
        of: find.byType(ElsaDialog),
        matching: find.text(s.integrationDisconnect),
      ),
    );
    expect(inItem('Strava', s.integrationDisconnected), findsOneWidget);
    expect(find.text(s.integrationUnlinked('Strava')), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('Apple Health: permiso negado y «Reconectar» desde Ajustes', (
    tester,
  ) async {
    await tester.runAsync(() => setUpWorld(healthGranted: false));
    await signIn(tester);
    await openDevices(tester);

    await tap(tester, inItem('Apple Health', s.integrationConnect));
    expect(find.byType(HealthPermissionPage), findsOneWidget);
    expect(find.text(s.healthHistory), findsOneWidget);
    expect(find.text(s.healthReads), findsOneWidget);
    await tapText(tester, s.continueLabel);

    expect(find.byType(HealthPermissionPage), findsNothing);
    expect(
      inItem('Apple Health', s.integrationPermissionDenied),
      findsOneWidget,
    );
    await dismissToast(tester);

    // Ajustes simulados conceden el permiso.
    await tap(tester, inItem('Apple Health', s.integrationReconnect));
    expect(inItem('Apple Health', s.integrationConnected), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('cuenta ligada a otro perfil: «ERROR DE CONEXION» y volver al '
      'perfil', (tester) async {
    await tester.runAsync(
      () => setUpWorld(
        initial: FakeIntegrationsRemoteDataSource.allDisconnected,
        linkedElsewhere: {IntegrationProvider.strava},
      ),
    );
    await signIn(tester);
    await openDevices(tester);

    await tap(tester, inItem('Strava', s.integrationConnect));
    expect(find.text(s.oauthErrorTitle), findsOneWidget);
    expect(find.text(s.oauthLinkedElsewhere('Strava')), findsOneWidget);
    await tapText(tester, s.retry);
    expect(find.text(s.oauthErrorTitle), findsOneWidget);

    await tapText(tester, s.oauthBackToProfile);
    expect(find.byType(HomeShellPage), findsOneWidget);
    expect(find.byType(DevicesPage), findsNothing);
    expect(find.text(s.profileEdit), findsOneWidget);
  });

  testWidgets('Dispositivos en tema claro y teléfono pequeño, sin '
      'desbordes', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester, size: const Size(360, 640));
    await openDevices(tester);
    await tester.tap(find.byType(ElsaThemeToggle));
    await wait(tester);
    for (var i = 0; i < 4; i++) {
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -400),
      );
      await wait(tester);
    }
    expect(find.text('Apple Health'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compartir mi ubicación desde Entreno: validar, envío fallido, '
      'cortar y falta el permiso', (tester) async {
    final location = FakeLocationDataSource(granted: false);
    await tester.runAsync(
      () => setUpWorld(
        trackingRemote: FakeLiveTrackingRemoteDataSource(
          latency: Duration.zero,
          failingPhones: {'3105550101'},
        ),
        locationData: location,
      ),
    );
    await signIn(tester);
    await tapText(tester, s.navTraining);
    await tapText(tester, s.shareLocation);
    expect(find.byType(TrackingPage), findsOneWidget);
    expect(find.text(s.trackingDisclaimer), findsOneWidget);
    expect(find.text(s.trackingSyncCardTitle), findsOneWidget);

    // Sin elegir.
    await tapText(tester, s.trackingAccept);
    expect(find.text(s.trackingNoRecipient), findsOneWidget);

    // Consentimiento.
    await tapText(tester, s.contactLine('Marta Gómez', '300 123 4567'));
    await tester.enterText(find.byType(EditableText), '310 555 0101');
    await wait(tester);
    expect(
      find.text(s.trackingConsent(['Marta Gómez'], ['310 555 0101'])),
      findsOneWidget,
    );

    // Falta el permiso → «Ir a Ajustes» lo concede y empieza.
    await tapText(tester, s.trackingAccept);
    expect(find.text(s.trackingPermissionTitle), findsOneWidget);
    await tapText(tester, s.trackingGoToSettings);
    expect(location.granted, isTrue);

    // Seguimiento activo con envío fallido.
    expect(find.text(s.trackingSharing), findsOneWidget);
    expect(find.text(s.trackingProfileData), findsOneWidget);
    expect(find.text('310 555 0101'), findsOneWidget);
    // La estatura sale del perfil (fuente única).
    final heightCm = sl<ProfileRepository>().current!.body.heightCm!;
    expect(find.text(s.trackingHeightValue(heightCm / 100)), findsOneWidget);
    expect(find.text(s.trackingSendFailed), findsOneWidget);

    await tapText(tester, s.trackingStop);
    expect(find.text(s.trackingStopped), findsOneWidget);
    expect(find.text(s.trackingAccept), findsOneWidget);
    await dismissToast(tester);
  });
}
