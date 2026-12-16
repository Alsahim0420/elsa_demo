import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/domain/person_ref.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/clubs/data/datasources/fake_clubs_remote_data_source.dart';
import 'package:app_elsa_360/features/events/presentation/pages/event_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/home/presentation/widgets/home_top_bar.dart';
import 'package:app_elsa_360/features/notifications/data/datasources/fake_notifications_remote_data_source.dart';
import 'package:app_elsa_360/features/notifications/data/datasources/push_notifications_data_source.dart';
import 'package:app_elsa_360/features/notifications/data/models/notification_models.dart';
import 'package:app_elsa_360/features/notifications/domain/entities/app_notification.dart';
import 'package:app_elsa_360/features/notifications/domain/entities/push_permission.dart';
import 'package:app_elsa_360/features/notifications/presentation/widgets/notification_permission_sheet.dart';
import 'package:app_elsa_360/features/notifications/presentation/widgets/notifications_sheet.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/basic_profile.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';

const s = AppStringsEs();
const _me = 'u-google';
const _laura = PersonRef(id: _me, name: 'Laura Gómez');

/// Notificaciones en la app completa (`ElsaApp`) a tamaño de teléfono, con
/// la cuenta de Laura (Google). Sin `pumpAndSettle`: los esqueletos se
/// animan sin fin.
void main() {
  late InMemoryOnboardingLocalDataSource local;
  late FakeNotificationsRemoteDataSource remote;
  late FakePushNotificationsDataSource push;
  late FakeClubsRemoteDataSource clubs;

  Future<void> setUpWorld({
    PushPermission permission = PushPermission.granted,
  }) async {
    local = InMemoryOnboardingLocalDataSource();
    push = FakePushNotificationsDataSource(status: permission);
    remote = FakeNotificationsRemoteDataSource(
      latency: Duration.zero,
      push: push,
    );
    clubs = FakeClubsRemoteDataSource(latency: Duration.zero);
    await initTestDependencies(
      onboardingLocal: local,
      clubsRemote: clubs,
      notificationsRemote: remote,
      pushNotifications: push,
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

  /// Deja pasar el aviso y el mensaje de abajo (se van solos).
  Future<void> letNoticesGo(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
    await wait(tester);
  }

  Finder badge(String count) =>
      find.descendant(of: find.byType(HomeTopBar), matching: find.text(count));

  /// Abre la app; con [signIn] entra con Google y llega a Inicio.
  Future<void> launch(
    WidgetTester tester, {
    bool signIn = true,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(
      () => local.write(
        _me,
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
    if (!signIn) return;
    await tester.tap(find.text(s.continueWithGoogle));
    await wait(tester);
    expect(find.byType(HomeShellPage), findsOneWidget);
  }

  Future<void> openBell(WidgetTester tester) async {
    await tap(tester, find.byType(ElsaNotificationBell));
    expect(find.byType(NotificationsSheet), findsOneWidget);
  }

  Map<String, dynamic> eventPayload() => NotificationModel(
    id: 'n-push-evento',
    type: NotificationType.eventRegistered,
    createdAt: DateTime.now(),
    target: const NotificationTargetModel(
      kind: NotificationTargetKind.event,
      id: 'ev-alma',
      name: 'Rodada ELSA x Ālma',
    ),
  ).toJson();

  testWidgets('llega una: aviso arriba, la campana sube y tocarlo abre su '
      'destino', (tester) async {
    await tester.runAsync(setUpWorld);
    await launch(tester);
    expect(badge('7'), findsOneWidget);

    remote.simulateArrival(_laura, type: NotificationType.eventRegistered);
    await wait(tester);
    expect(badge('8'), findsOneWidget);
    expect(find.byType(ElsaInAppNotice), findsOneWidget);
    expect(find.text(s.notifyEventRegistered), findsOneWidget);
    await letNoticesGo(tester);
    expect(find.byType(ElsaInAppNotice), findsNothing);
  });

  testWidgets('bandeja: grupos, tocar abre el destino y queda leída', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await launch(tester);
    await openBell(tester);
    await wait(tester);
    expect(find.text(s.notificationsTitle), findsWidgets);
    expect(find.text(s.notificationsMarkAll), findsOneWidget);
    expect(find.text(s.notificationsToday.toUpperCase()), findsOneWidget);
    expect(find.text(s.notificationNew), findsWidgets);
    expect(find.text(s.notifyEventInvite('Andrés Rojas')), findsOneWidget);

    await tapText(tester, s.notifyClubEventCreatedTitle('Club Gran Fondo'));
    expect(find.byType(NotificationsSheet), findsNothing);
    expect(find.byType(EventPage), findsOneWidget);
    expect(find.text('Rodada ELSA x Ālma'), findsWidgets);
    Navigator.of(tester.element(find.byType(EventPage))).pop();
    await wait(tester);
    expect(badge('6'), findsOneWidget);
  });

  testWidgets('«Marcar todas» deja la campana sin número', (tester) async {
    await tester.runAsync(setUpWorld);
    await launch(tester);
    await openBell(tester);
    await wait(tester);
    await tapText(tester, s.notificationsMarkAll);
    expect(find.text(s.notificationsMarkAll), findsNothing);
    expect(find.text(s.notificationNew), findsNothing);
    await tap(
      tester,
      find.descendant(
        of: find.byType(ElsaSheetHeader),
        matching: find.byWidgetPredicate(
          (w) => w is ElsaPressable && w.semanticLabel == s.close,
        ),
      ),
    );
    expect(find.byType(NotificationsSheet), findsNothing);
    expect(badge('7'), findsNothing);
    expect(badge('0'), findsNothing);
  });

  testWidgets('aprobar una solicitud desde la bandeja', (tester) async {
    await tester.runAsync(setUpWorld);
    await launch(tester);
    await openBell(tester);
    await wait(tester);
    final body = find.text(
      s.notifyClubJoinRequest('Carlos Mejía', 'Grupeta La Calera'),
    );
    expect(body, findsOneWidget);
    final item = find.ancestor(
      of: body,
      matching: find.byType(ElsaNotificationItem),
    );
    await tap(
      tester,
      find.descendant(of: item, matching: find.text(s.notificationAccept)),
    );
    expect(
      find.descendant(of: item, matching: find.text(s.notificationAccepted)),
      findsOneWidget,
    );
    final requests = await tester.runAsync(
      () => clubs.fetchRequests(FakeNotificationsRemoteDataSource.caleraClubId),
    );
    expect(
      requests!.map((r) => r.id),
      isNot(contains(FakeNotificationsRemoteDataSource.requestId)),
    );
  });

  testWidgets('apagar un tipo en Preferencias: ya no avisa', (tester) async {
    await tester.runAsync(setUpWorld);
    await launch(tester);
    await tapText(tester, s.navProfile);
    await tapText(tester, s.profileEdit);
    await tapText(tester, s.preferencesTitle);
    await tapText(tester, s.notifySocial);
    await tapText(tester, s.save);
    expect(
      sl<ProfileRepository>().current!.preferences.notifications.social,
      isFalse,
    );
    await letNoticesGo(tester);

    remote.simulateArrival(_laura);
    await wait(tester);
    expect(find.byType(ElsaInAppNotice), findsNothing);
  });

  testWidgets('tocada sin sesión: al entrar abre su destino', (tester) async {
    await tester.runAsync(setUpWorld);
    await launch(tester, signIn: false);
    push.simulateTap(eventPayload());
    await wait(tester);
    expect(find.byType(EventPage), findsNothing);

    await tester.tap(find.text(s.continueWithGoogle));
    await wait(tester);
    await wait(tester);
    expect(find.byType(EventPage), findsOneWidget);
    expect(find.text('Rodada ELSA x Ālma'), findsWidgets);
  });

  testWidgets('«Activar notificaciones»: negado muestra el error', (
    tester,
  ) async {
    await tester.runAsync(
      () => setUpWorld(permission: PushPermission.notDetermined),
    );
    push.grant = false;
    await launch(tester);
    showNotificationPermissionSheet(tester.element(find.byType(HomeShellPage)));
    await wait(tester);
    expect(find.text(s.pushBody), findsOneWidget);
    await tap(tester, find.widgetWithText(ElsaButton, s.pushTitle));
    expect(find.text(s.pushError), findsOneWidget);
    expect(push.requests, 1);
  });

  testWidgets('«Activar notificaciones»: concedido se cierra y avisa', (
    tester,
  ) async {
    await tester.runAsync(
      () => setUpWorld(permission: PushPermission.notDetermined),
    );
    await launch(tester);
    showNotificationPermissionSheet(tester.element(find.byType(HomeShellPage)));
    await wait(tester);
    await tap(tester, find.widgetWithText(ElsaButton, s.pushTitle));
    expect(find.text(s.pushBody), findsNothing);
    expect(find.text(s.pushGranted), findsOneWidget);
    expect(remote.devices, hasLength(1));
    await letNoticesGo(tester);
  });

  testWidgets('teléfono pequeño, tema claro y letra grande: sin desbordes', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await launch(tester, size: const Size(320, 568));
    await tap(tester, find.byType(ElsaThemeToggle));
    await openBell(tester);
    await wait(tester);
    await tester.drag(find.byType(NotificationsSheet), const Offset(0, -3000));
    await wait(tester);
    expect(tester.takeException(), isNull);
  });
}
