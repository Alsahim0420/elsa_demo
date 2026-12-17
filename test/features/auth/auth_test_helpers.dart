import 'package:app_elsa_360/features/club_elsa/data/datasources/club_elsa_remote_data_source.dart';
import 'package:app_elsa_360/features/club_elsa/data/datasources/fake_club_elsa_remote_data_source.dart';
import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/theme/theme.dart';
import 'package:app_elsa_360/features/auth/data/datasources/fake_auth_remote_data_source.dart';
import 'package:app_elsa_360/features/auth/data/datasources/fake_social_auth_data_source.dart';
import 'package:app_elsa_360/features/auth/domain/entities/social_provider.dart';
import 'package:app_elsa_360/features/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:app_elsa_360/features/challenges/data/datasources/challenges_local_data_source.dart';
import 'package:app_elsa_360/features/challenges/data/datasources/fake_challenges_remote_data_source.dart';
import 'package:app_elsa_360/features/clubs/data/datasources/fake_clubs_remote_data_source.dart';
import 'package:app_elsa_360/features/coach/data/datasources/fake_coach_remote_data_source.dart';
import 'package:app_elsa_360/features/events/data/datasources/events_local_data_source.dart';
import 'package:app_elsa_360/features/events/data/datasources/fake_events_remote_data_source.dart';
import 'package:app_elsa_360/features/events/domain/repositories/event_device.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/data/datasources/gpx_file_source.dart';
import 'package:app_elsa_360/features/home/data/datasources/fake_home_remote_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/fake_integrations_remote_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/health_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/provider_auth_data_source.dart';
import 'package:app_elsa_360/features/live_tracking/data/datasources/live_tracking_remote_data_source.dart';
import 'package:app_elsa_360/features/live_tracking/data/datasources/location_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/fake_health_permission_service.dart';
import 'package:app_elsa_360/features/profile/data/datasources/fake_profile_remote_data_source.dart';
import 'package:app_elsa_360/features/profile/data/datasources/profile_photo_source.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/fake_onboarding_remote_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/notifications/data/datasources/fake_notifications_remote_data_source.dart';
import 'package:app_elsa_360/features/notifications/data/datasources/local_reminders_data_source.dart';
import 'package:app_elsa_360/features/notifications/data/datasources/notifications_local_data_source.dart';
import 'package:app_elsa_360/features/notifications/data/datasources/push_notifications_data_source.dart';
import 'package:app_elsa_360/features/notifications/domain/entities/push_permission.dart';
import 'package:app_elsa_360/features/social/data/datasources/fake_social_remote_data_source.dart';
import 'package:app_elsa_360/features/training/data/datasources/fake_training_remote_data_source.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';

/// Dependencias simuladas sin latencia (el progreso del onboarding se
/// guarda en memoria).
Future<void> initTestDependencies({
  List<SocialProvider> providers = SocialProvider.values,
  FakeOnboardingRemoteDataSource? onboardingRemote,
  OnboardingLocalDataSource? onboardingLocal,
  FakeHealthPermissionService? healthPermissions,
  FakeGoalsRemoteDataSource? goalsRemote,
  FakeGpxFileSource? gpxFiles,
  FakeHomeRemoteDataSource? homeRemote,
  FakeTrainingRemoteDataSource? trainingRemote,
  FakeIntegrationsRemoteDataSource? integrationsRemote,
  FakeProviderAuthDataSource? providerAuth,
  FakeHealthDataSource? healthData,
  FakeLiveTrackingRemoteDataSource? trackingRemote,
  FakeLocationDataSource? locationData,
  FakeProfileRemoteDataSource? profileRemote,
  FakeProfilePhotoSource? profilePhotos,
  FakeCoachRemoteDataSource? coachRemote,
  FakeSocialRemoteDataSource? socialRemote,
  FakeClubsRemoteDataSource? clubsRemote,
  FakeChallengesRemoteDataSource? challengesRemote,
  ChallengesLocalDataSource? challengesLocal,
  FakeEventsRemoteDataSource? eventsRemote,
  EventsLocalDataSource? eventsLocal,
  EventDevice? eventDevice,
  FakeNotificationsRemoteDataSource? notificationsRemote,
  FakePushNotificationsDataSource? pushNotifications,
  FakeLocalRemindersDataSource? localReminders,
  NotificationsLocalDataSource? notificationsLocal,
  FakeBillingRemoteDataSource? billingRemote,
  FakeExternalPayments? externalPayments,
  FakeStorePurchases? storePurchases,
  DateTime Function()? billingNow,
  FakeClubElsaRemoteDataSource? clubElsaRemote,
  ReferralShare? referralShare,
}) {
  final clubs =
      clubsRemote ?? FakeClubsRemoteDataSource(latency: Duration.zero);
  // Permiso ya dado: «Activar notificaciones» solo sale en sus pruebas.
  final push =
      pushNotifications ??
      FakePushNotificationsDataSource(status: PushPermission.granted);
  return initDependencies(
    authRemote: FakeAuthRemoteDataSource(latency: Duration.zero),
    socialAuth: FakeSocialAuthDataSource(
      availableProviders: providers,
      latency: Duration.zero,
    ),
    onboardingRemote:
        onboardingRemote ??
        FakeOnboardingRemoteDataSource(latency: Duration.zero),
    onboardingLocal: onboardingLocal ?? InMemoryOnboardingLocalDataSource(),
    healthPermissions:
        healthPermissions ?? FakeHealthPermissionService(available: true),
    goalsRemote:
        goalsRemote ?? FakeGoalsRemoteDataSource(latency: Duration.zero),
    gpxFiles: gpxFiles ?? FakeGpxFileSource(),
    racePlanLatency: Duration.zero,
    homeRemote: homeRemote ?? FakeHomeRemoteDataSource(latency: Duration.zero),
    homeSlowAfter: Duration.zero,
    trainingRemote:
        trainingRemote ?? FakeTrainingRemoteDataSource(latency: Duration.zero),
    integrationsRemote:
        integrationsRemote ??
        FakeIntegrationsRemoteDataSource(latency: Duration.zero),
    providerAuth:
        providerAuth ?? FakeProviderAuthDataSource(latency: Duration.zero),
    healthData: healthData ?? FakeHealthDataSource(latency: Duration.zero),
    trackingRemote:
        trackingRemote ??
        FakeLiveTrackingRemoteDataSource(latency: Duration.zero),
    locationData: locationData ?? FakeLocationDataSource(),
    profileRemote:
        profileRemote ?? FakeProfileRemoteDataSource(latency: Duration.zero),
    profilePhotos:
        profilePhotos ?? FakeProfilePhotoSource(latency: Duration.zero),
    coachRemote:
        coachRemote ??
        FakeCoachRemoteDataSource(
          latency: Duration.zero,
          openLatency: Duration.zero,
        ),
    socialRemote:
        socialRemote ?? FakeSocialRemoteDataSource(latency: Duration.zero),
    socialDebounce: Duration.zero,
    clubsRemote: clubs,
    clubsDebounce: Duration.zero,
    challengesLocal: challengesLocal ?? InMemoryChallengesLocalDataSource(),
    challengesRemote:
        challengesRemote ??
        FakeChallengesRemoteDataSource(
          latency: Duration.zero,
          myClubs: () => clubs.memberIds,
        ),
    eventsRemote:
        eventsRemote ??
        FakeEventsRemoteDataSource(
          latency: Duration.zero,
          adminClubs: () => clubs.adminIds,
        ),
    eventsLocal: eventsLocal ?? InMemoryEventsLocalDataSource(),
    eventDevice: eventDevice,
    pushNotifications: push,
    notificationsRemote:
        notificationsRemote ??
        FakeNotificationsRemoteDataSource(latency: Duration.zero, push: push),
    localReminders: localReminders ?? FakeLocalRemindersDataSource(),
    notificationsLocal:
        notificationsLocal ?? InMemoryNotificationsLocalDataSource(),
    notificationArrivalAfter: null,
    // Freemium por defecto: cada prueba de Pro elige su caso.
    billingRemote:
        billingRemote ??
        FakeBillingRemoteDataSource(latency: Duration.zero, now: billingNow),
    externalPayments:
        externalPayments ?? FakeExternalPayments(latency: Duration.zero),
    storePurchases: storePurchases ?? FakeStorePurchases(),
    billingNow: billingNow,
    clubElsaRemote:
        clubElsaRemote ??
        FakeClubElsaRemoteDataSource(latency: Duration.zero, now: billingNow),
    referralShare: referralShare,
  );
}

/// Pantalla alta para que el formulario entero quepa sin desplazar.
void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Monta una página de acceso suelta, con tema y el `AuthBloc` global.
Future<void> pumpAuthPage(WidgetTester tester, Widget page) async {
  useTallScreen(tester);
  await tester.pumpWidget(
    BlocProvider.value(
      value: sl<AuthBloc>(),
      child: MaterialApp(
        theme: ElsaTheme.dark(useGoogleFonts: false),
        home: page,
      ),
    ),
  );
}

/// Campo de texto número [index] (en orden de aparición).
Finder textField(int index) => find.byType(TextField).at(index);

/// Deja correr el bloc y la animación unos fotogramas (el anillo de carga es
/// infinito: no se puede usar `pumpAndSettle`).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
