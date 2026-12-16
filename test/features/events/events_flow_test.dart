import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/clubs/data/datasources/fake_clubs_remote_data_source.dart';
import 'package:app_elsa_360/features/events/data/datasources/fake_events_remote_data_source.dart';
import 'package:app_elsa_360/features/events/presentation/pages/event_check_in_page.dart';
import 'package:app_elsa_360/features/events/presentation/pages/event_form_page.dart';
import 'package:app_elsa_360/features/events/presentation/pages/event_manage_page.dart';
import 'package:app_elsa_360/features/events/presentation/pages/event_page.dart';
import 'package:app_elsa_360/features/events/presentation/pages/events_view.dart';
import 'package:app_elsa_360/features/events/presentation/pages/tickets_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';

const s = AppStringsEs();

/// Eventos en la app completa (`ElsaApp`) a tamaño de teléfono, con la
/// cuenta de Laura (Google, plan Free). Sin `pumpAndSettle`: los esqueletos
/// se animan sin fin.
void main() {
  late InMemoryOnboardingLocalDataSource local;
  late FakeEventsRemoteDataSource remote;

  Future<void> setUpWorld({bool emptyWorld = false}) async {
    local = InMemoryOnboardingLocalDataSource();
    final clubs = FakeClubsRemoteDataSource(latency: Duration.zero);
    remote = FakeEventsRemoteDataSource(
      latency: Duration.zero,
      emptyWorld: emptyWorld,
      adminClubs: () => clubs.adminIds,
    );
    await initTestDependencies(
      onboardingLocal: local,
      clubsRemote: clubs,
      eventsRemote: remote,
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

  Future<void> dismissToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await wait(tester);
  }

  Future<void> back(WidgetTester tester) => tap(
    tester,
    find
        .descendant(
          of: find.byType(ElsaTitleBar),
          matching: find.byType(ElsaIconButton),
        )
        .first,
  );

  Future<void> type(WidgetTester tester, String hint, String text) async {
    final f = find.byWidgetPredicate(
      (w) => w is ElsaTextField && w.placeholder == hint,
    );
    await tester.ensureVisible(f);
    await tester.enterText(
      find.descendant(of: f, matching: find.byType(TextField)),
      text,
    );
    await wait(tester);
  }

  /// Baja la lista de [page] hasta que aparezca [f].
  Future<void> scrollTo(WidgetTester tester, Type page, Finder f) async {
    final list = find
        .descendant(of: find.byType(page), matching: find.byType(Scrollable))
        .first;
    for (var i = 0; i < 60 && f.evaluate().isEmpty; i++) {
      await tester.drag(list, const Offset(0, -250));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.ensureVisible(f.first);
    await wait(tester);
  }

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

  Future<void> openTab(WidgetTester tester) async {
    await tapText(tester, s.navCommunity);
    await tapText(tester, s.communityEvents);
    expect(find.byType(EventsView), findsOneWidget);
  }

  Future<void> openEvent(WidgetTester tester, String name) async {
    await scrollTo(tester, EventsView, find.text(name));
    await tapText(tester, name);
    expect(find.byType(EventPage), findsOneWidget);
  }

  testWidgets('inscribirme, verlo en Mis eventos y cancelar con confirmación', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await openEvent(tester, 'Subida a La Calera');

    await tapText(tester, s.eventJoin);
    expect(find.text(s.eventJoined), findsOneWidget);
    expect(find.text(s.eventLeave), findsOneWidget);
    await dismissToast(tester);
    await back(tester);

    // Mis eventos lo tiene sin recargar.
    await tester.drag(find.byType(EventsView), const Offset(0, 6000));
    await wait(tester);
    await tapText(tester, s.eventMine);
    await openEvent(tester, 'Subida a La Calera');

    await tapText(tester, s.eventLeave);
    expect(find.text(s.eventLeaveTitle), findsOneWidget);
    await tapText(tester, s.cancel);
    expect(find.text(s.eventLeave), findsOneWidget);
    await tapText(tester, s.eventLeave);
    await tapText(tester, s.eventConfirm);
    expect(find.text(s.eventLeftToast), findsOneWidget);
    expect(find.text(s.eventJoin), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('inscribirme falla: se revierte y avisa', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await openEvent(tester, 'Rodadores del Norte');
    await tapText(tester, s.eventJoin);
    expect(find.text(s.eventActionFailed), findsOneWidget);
    expect(find.text(s.eventJoin), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('cupo lleno: lista de espera', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await openEvent(tester, 'Fondo nocturno por la Sabana');
    await tapText(tester, s.eventJoinWaitlistButton);
    expect(find.text(s.eventWaitlisted), findsOneWidget);
    expect(find.text(s.eventLeaveWaitlist), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('crear un evento: errores, aviso al salir y abre el detalle', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await tapText(tester, s.eventCreate);
    expect(find.byType(EventFormPage), findsOneWidget);

    await tapText(tester, s.eventNext);
    expect(find.text(s.validationRequired), findsWidgets);

    await type(tester, s.eventNameHint, 'Subida a Patios');
    await back(tester);
    expect(find.text(s.unsavedTitle), findsOneWidget);
    await tapText(tester, s.unsavedKeep);

    final day = DateTime.now().add(const Duration(days: 6));
    String two(int v) => v.toString().padLeft(2, '0');
    await type(
      tester,
      'DD/MM/AAAA',
      '${two(day.day)}${two(day.month)}${day.year}',
    );
    await type(tester, 'HH:MM', '0600');
    await type(tester, s.eventPlaceHint, 'Parque del Perro, Bogotá');
    await tapText(tester, s.eventNext);
    expect(find.text(s.eventStep(2, 3)), findsOneWidget);
    await tapText(tester, s.eventNext);
    expect(find.text(s.eventStep(3, 3)), findsOneWidget);
    await tapText(tester, s.eventSkip);

    expect(find.byType(EventFormPage), findsNothing);
    expect(find.byType(EventPage), findsOneWidget);
    expect(find.text('Subida a Patios'), findsWidgets);
    expect(find.text(s.eventManage), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('validar entradas en la puerta: manual y resultado', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await openEvent(tester, 'Rodada en curso');
    await tapText(tester, s.eventValidateEntries);
    expect(find.byType(EventCheckInPage), findsOneWidget);
    expect(find.text(s.eventCheckedIn(23, 37)), findsOneWidget);

    await type(tester, s.eventSearchDoor, 'persona30@correo.com');
    await tapText(tester, s.eventManualCheckIn);
    expect(find.text(s.eventCheckValid), findsOneWidget);
    expect(find.text(s.eventCheckedIn(24, 37)), findsOneWidget);
    await tapText(tester, s.eventReadNext);
    expect(find.text(s.eventCheckValid), findsNothing);

    // La cámara aún no está.
    await tapText(tester, s.eventScan);
    expect(find.text(s.eventScanUnavailable), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('Mis QRs desde el perfil: vigentes, historial y QR', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await tapText(tester, s.navProfile);
    await tapText(tester, s.profileMyQrs);
    expect(find.byType(TicketsPage), findsOneWidget);
    expect(find.text('Rodada ELSA x Ālma'), findsOneWidget);

    await tap(tester, find.text(s.eventShowQr).first);
    expect(find.byType(TicketPage), findsOneWidget);
    expect(find.text(s.eventShowAtDoor), findsOneWidget);
    await back(tester);

    await tapText(tester, s.eventTicketsHistory);
    expect(find.text(s.eventTicketUsed), findsWidgets);
    expect(find.text(s.eventTicketCancelled), findsOneWidget);
  });

  testWidgets('sin eventos y con error al cargar', (tester) async {
    await tester.runAsync(() => setUpWorld(emptyWorld: true));
    await signIn(tester);
    await openTab(tester);
    expect(find.text(s.eventEmpty), findsOneWidget);
    remote.failLoads = true;
    await tapText(tester, s.eventMine);
    expect(find.text(s.eventListError), findsOneWidget);
    remote.failLoads = false;
    await tapText(tester, s.retry);
    expect(find.text(s.eventEmptyMine), findsOneWidget);
  });

  testWidgets('teléfono pequeño, tema claro y letra grande: sin desbordes', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await signIn(tester, size: const Size(320, 568));
    await tap(tester, find.byType(ElsaThemeToggle));
    await openTab(tester);
    for (final name in [
      'Rodada ELSA x Ālma',
      'Fondo nocturno por la Sabana',
      'Clásica ELSA',
      'Vuelta al Embalse',
      'Rodada en curso',
    ]) {
      await tester.drag(find.byType(EventsView), const Offset(0, 6000));
      await wait(tester);
      await openEvent(tester, name);
      await tapText(tester, s.eventParticipants);
      await tapText(tester, s.eventInfo);
      await back(tester);
    }
    await tester.drag(find.byType(EventsView), const Offset(0, 6000));
    await wait(tester);
    await tapText(tester, s.eventCreate);
    expect(find.byType(EventFormPage), findsOneWidget);
    await back(tester);

    // La puerta, con la búsqueda manual.
    await openEvent(tester, 'Rodada en curso');
    await tapText(tester, s.eventValidateEntries);
    await type(tester, s.eventSearchDoor, 'persona');
    await back(tester);
    await back(tester);

    // Gestionar (organizo).
    await tester.drag(find.byType(EventsView), const Offset(0, 6000));
    await wait(tester);
    await openEvent(tester, 'Rodada del club hoy');
    await tapText(tester, s.eventManage);
    expect(find.byType(EventManagePage), findsOneWidget);
    await back(tester);
    await back(tester);

    expect(tester.takeException(), isNull);
  });

  // Perfil se abre con la letra normal: «Actividades recientes» ya se sale
  // a 320 px con letra 1,3 (no es de Eventos).
  testWidgets('Mis QRs en teléfono pequeño y tema claro: sin desbordes', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester, size: const Size(320, 568));
    await tap(tester, find.byType(ElsaThemeToggle));
    await tapText(tester, s.navProfile);
    await tapText(tester, s.profileMyQrs);
    await tap(tester, find.text(s.eventShowQr).first);
    await back(tester);
    await tapText(tester, s.eventTicketsHistory);
    await back(tester);
    expect(tester.takeException(), isNull);
  });
}
