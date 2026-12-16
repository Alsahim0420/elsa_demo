import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/clubs/data/datasources/fake_clubs_remote_data_source.dart';
import 'package:app_elsa_360/features/clubs/presentation/pages/club_chat_page.dart';
import 'package:app_elsa_360/features/clubs/presentation/pages/club_form_page.dart';
import 'package:app_elsa_360/features/clubs/presentation/pages/club_members_page.dart';
import 'package:app_elsa_360/features/clubs/presentation/pages/club_page.dart';
import 'package:app_elsa_360/features/clubs/presentation/pages/club_search_page.dart';
import 'package:app_elsa_360/features/clubs/presentation/pages/clubs_tab.dart';
import 'package:app_elsa_360/features/events/presentation/pages/event_form_page.dart';
import 'package:app_elsa_360/features/events/presentation/pages/event_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:flutter/services.dart';
import 'package:app_elsa_360/features/billing/domain/entities/pro_feature.dart';
import 'package:app_elsa_360/features/billing/presentation/widgets/billing_texts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';
import '../billing/billing_flow_helpers.dart';

const s = AppStringsEs();

/// Clubes en la app completa (`ElsaApp`) a tamaño de teléfono, con la cuenta
/// de Laura (Google, plan Freemium). Sin `pumpAndSettle`: los esqueletos se
/// animan sin fin.
void main() {
  late InMemoryOnboardingLocalDataSource local;

  Future<void> setUpWorld({bool emptyWorld = false}) async {
    local = InMemoryOnboardingLocalDataSource();
    await initTestDependencies(
      onboardingLocal: local,
      clubsRemote: FakeClubsRemoteDataSource(
        latency: Duration.zero,
        emptyWorld: emptyWorld,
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

  Future<void> dismissToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await wait(tester);
  }

  Finder iconButton(String label) => find.byWidgetPredicate(
    (w) => w is ElsaIconButton && w.semanticLabel == label,
  );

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
    for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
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

  Future<void> openFromCommunity(WidgetTester tester, String name) async {
    await tapText(tester, s.navCommunity);
    // Puede haber quedado abajo de una visita anterior.
    await tester.drag(find.byType(ClubsTab), const Offset(0, 4000));
    await wait(tester);
    await scrollTo(tester, ClubsTab, find.text(name));
    await tapText(tester, name);
    expect(find.byType(ClubPage), findsOneWidget);
  }

  testWidgets('buscar un club, unirse y verlo en mis clubes', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await tapText(tester, s.navCommunity);
    await scrollTo(tester, ClubsTab, find.text(s.clubsSearch));
    await tapText(tester, s.clubsSearch);
    expect(find.byType(ClubSearchPage), findsOneWidget);
    await type(tester, s.clubsSearchHint, 'gran fondo world');
    await tapText(tester, 'UCI Gran Fondo World Series Colombia');
    expect(find.text('Público · 184 miembros'), findsOneWidget);
    // Quien no está dentro no ve opciones de miembro.
    expect(find.text(s.clubLeave), findsNothing);

    await tapText(tester, s.clubJoin);
    expect(find.text('Público · 185 miembros · Miembro'), findsOneWidget);
    expect(find.text(s.clubJoin), findsNothing);
    expect(
      find.text(s.clubJoined('UCI Gran Fondo World Series Colombia')),
      findsOneWidget,
    );
    await dismissToast(tester);

    await back(tester);
    await back(tester);
    expect(
      find.text('Ciclismo · 185 miembros · Miembro', skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('pedir entrada a uno privado y cancelarla', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openFromCommunity(tester, 'Trail Andes');
    expect(find.text(s.clubPrivate), findsOneWidget);
    expect(find.text(s.clubEvents), findsNothing);
    expect(iconButton(s.moreOptions), findsNothing);

    await tapText(tester, s.clubRequest);
    expect(find.text(s.clubRequestSent('Trail Andes')), findsOneWidget);
    expect(find.text(s.clubRequest), findsNothing);
    await tapText(tester, s.clubCancelRequest);
    expect(find.text(s.clubRequest), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('administrar: aceptar, rechazar con confirmación y CLUB-028', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openFromCommunity(tester, 'Grupeta La Calera');
    expect(find.text(s.clubRequests(2).toUpperCase()), findsOneWidget);
    expect(find.text(s.clubNoEventsAdmin), findsOneWidget);

    await tap(tester, find.text(s.clubAccept).first);
    expect(find.text(s.clubRequests(1).toUpperCase()), findsOneWidget);
    expect(find.text('Privado · 13 miembros · Administrador'), findsOneWidget);
    await dismissToast(tester);

    // Esta siempre falla: la solicitud vuelve.
    await tapText(tester, s.clubReject);
    expect(find.text(s.clubRejectTitle('Valentina Cárdenas')), findsOneWidget);
    await tapText(tester, s.clubReject);
    expect(find.text(s.clubActionFailed), findsOneWidget);
    expect(find.text(s.clubRequests(1).toUpperCase()), findsOneWidget);
    await dismissToast(tester);

    // Único administrador: primero asigna a otra persona.
    await scrollTo(tester, ClubPage, find.text(s.clubLeave));
    await tapText(tester, s.clubLeave);
    expect(find.text(s.clubSoleAdminBody), findsOneWidget);
    await tapText(tester, s.clubAssignAdmin);
    expect(find.byType(ClubMembersPage), findsOneWidget);
    await tap(tester, iconButton(s.clubMemberOptions('Ana Restrepo')));
    await tapText(tester, s.clubMakeAdmin);
    await tapText(tester, s.clubConfirm);
    expect(find.text(s.clubMadeAdmin('Ana Restrepo')), findsOneWidget);
    await dismissToast(tester);

    await back(tester);
    await scrollTo(tester, ClubPage, find.text(s.clubLeave));
    await tapText(tester, s.clubLeave);
    await tapText(tester, s.clubLeaveConfirm);
    expect(find.text(s.clubPrivate), findsOneWidget);
    expect(find.text(s.clubRequest), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('crear un club: errores, aviso al salir y club abierto', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await tapText(tester, s.navCommunity);
    await scrollTo(tester, ClubsTab, find.text(s.clubsCreate));
    await tapText(tester, s.clubsCreate);
    expect(find.byType(ClubFormPage), findsOneWidget);
    await tapText(tester, s.clubCreateSubmit);
    expect(find.text(s.validationRequired), findsNWidgets(3));

    await type(tester, s.clubNameHint, 'Pedal Sur');
    await back(tester);
    expect(find.text(s.unsavedTitle), findsOneWidget);
    await tapText(tester, s.unsavedKeep);
    await type(tester, s.clubDescriptionHint, 'Rodamos los martes');
    await type(tester, s.clubCityHint, 'Cali');
    await tapText(tester, s.clubCreateSubmit);

    expect(find.byType(ClubFormPage), findsNothing);
    expect(find.byType(ClubPage), findsOneWidget);
    expect(find.text('Público · 1 miembro · Administrador'), findsOneWidget);
    await dismissToast(tester);

    // «Crear evento» desde el vacío de administrador abre el formulario de
    // Eventos (sus pruebas están en `events_flow_test.dart`).
    await tapText(tester, s.clubCreateEvent);
    expect(find.byType(EventFormPage), findsOneWidget);
    await back(tester);
    expect(find.byType(EventFormPage), findsNothing);

    // Eliminar cierra el club y lo quita de la lista.
    await tap(tester, iconButton(s.moreOptions));
    await tapText(tester, s.clubDelete);
    await tapText(tester, s.clubDeleteConfirm);
    expect(find.byType(ClubPage), findsNothing);
    expect(find.text('Pedal Sur'), findsNothing);
    await dismissToast(tester);
  });

  testWidgets('salir de un club desde Inicio y verlo en todas partes', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await scrollTo(tester, HomeShellPage, find.byType(ElsaClubTile));
    expect(find.byType(ElsaClubTile), findsNWidgets(3));
    expect(find.text('Rodar 16.000 km'), findsOneWidget);
    await tapText(tester, 'Elsa Club');
    expect(find.text(s.clubParticipationRow(3, 1)), findsOneWidget);
    await scrollTo(tester, ClubPage, find.text(s.clubLeave));
    await tapText(tester, s.clubLeave);
    expect(find.text(s.clubLeaveTitle('Elsa Club')), findsOneWidget);
    await tapText(tester, s.clubLeaveConfirm);
    expect(find.text(s.clubLeft('Elsa Club')), findsOneWidget);
    expect(find.text('Público · 183 miembros'), findsOneWidget);
    await dismissToast(tester);
    await back(tester);
    expect(find.byType(ElsaClubTile, skipOffstage: false), findsNWidgets(2));
    expect(find.text('Rodar 16.000 km', skipOffstage: false), findsNothing);
  });

  testWidgets('evento, reto, beneficio, chat e invitar', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await openFromCommunity(tester, 'Elsa Club');

    // El evento del club es el mismo de «12 · Eventos».
    await tapText(tester, 'Rodada de los domingos al Alto de Patios');
    expect(find.byType(EventPage), findsOneWidget);
    await back(tester);

    await tapText(tester, s.clubParticipationRow(3, 1));
    expect(find.text(s.clubParticipation(3, 'Elsa Club')), findsOneWidget);
    await tapText(tester, s.clubBenefitOpen);
    expect(find.text(s.clubQrBody), findsOneWidget);
    await back(tester);
    await back(tester);

    await tapText(tester, s.clubChallenges);
    await tapText(tester, '20.000 m de desnivel');
    await tapText(tester, s.clubParticipate);
    expect(find.text(s.clubChallengeMine), findsOneWidget);
    expect(find.text(s.clubParticipate), findsNothing);
    await dismissToast(tester);
    await back(tester);

    await tapText(tester, s.clubChat);
    expect(find.byType(ClubChatPage), findsOneWidget);
    await type(tester, s.clubChatHint, 'Allá nos vemos');
    await tap(tester, iconButton('Enviar'));
    expect(find.text('Allá nos vemos'), findsOneWidget);
    expect(find.text(s.clubMessageFailed), findsNothing);
    await back(tester);

    await tap(tester, iconButton(s.moreOptions));
    // Un miembro no ve opciones de administrador.
    expect(find.text(s.clubEdit), findsNothing);
    expect(find.text(s.clubDelete), findsNothing);
    await tapText(tester, s.clubInvite);
    expect(copied, endsWith(FakeClubsRemoteDataSource.elsaId));
    expect(find.text(s.clubInvited), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('sexto club con el plan Freemium: muro Pro, compra y entra', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openFromCommunity(tester, 'UCI Gran Fondo World Series Colombia');
    await tapText(tester, s.clubJoin);
    await dismissToast(tester);
    await back(tester);
    await scrollTo(tester, ClubsTab, find.text('Trail Andes'));
    await tapText(tester, 'Trail Andes');
    await tapText(tester, s.clubRequest);
    expect(find.text(s.wallTitle(ProFeature.clubs)), findsOneWidget);
    await tapText(tester, s.wantPro);
    await buyProAndContinue(tester);
    expect(find.text(s.clubRequestSent('Trail Andes')), findsOneWidget);
  });

  testWidgets('sin club: Inicio lleva a los sugeridos', (tester) async {
    await tester.runAsync(() => setUpWorld(emptyWorld: true));
    await signIn(tester);
    await scrollTo(tester, HomeShellPage, find.text(s.homeNoClubs));
    await tapText(tester, s.homeSuggestedClubs);
    expect(find.text(s.clubsMine), findsOneWidget);
  });

  testWidgets('teléfono pequeño, tema claro y letra grande: sin desbordes', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await signIn(tester, size: const Size(320, 568));
    await tap(tester, find.byType(ElsaThemeToggle));
    await openFromCommunity(tester, 'Grupeta La Calera');
    expect(
      Theme.of(tester.element(find.byType(ClubPage))).brightness,
      Brightness.light,
    );
    await tap(tester, iconButton(s.moreOptions));
    await tapText(tester, s.clubMembersTitle);
    await back(tester);
    for (final chip in [s.clubChallenges, s.clubHighlights]) {
      // Los chips se van de la pantalla al bajar.
      await tester.drag(find.byType(ClubPage), const Offset(0, 2000));
      await wait(tester);
      await tapText(tester, chip);
      await tapText(
        tester,
        chip == s.clubChallenges ? s.clubCreateChallenge : s.clubNewHighlight,
      );
      await back(tester);
    }
    await back(tester);
    await openFromCommunity(tester, 'Elsa Club');
    await tapText(tester, s.clubHighlights);
    await scrollTo(
      tester,
      ClubPage,
      find.text(
        'Resumen de la semana 13: gracias a quienes rodaron con el club.',
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
