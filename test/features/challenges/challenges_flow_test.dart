import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/challenges/data/datasources/fake_challenges_remote_data_source.dart';
import 'package:app_elsa_360/features/challenges/presentation/pages/challenge_form_page.dart';
import 'package:app_elsa_360/features/challenges/presentation/pages/challenge_page.dart';
import 'package:app_elsa_360/features/challenges/presentation/pages/challenges_tab.dart';
import 'package:app_elsa_360/features/clubs/data/datasources/fake_clubs_remote_data_source.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/fake_integrations_remote_data_source.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_connection.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_provider.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:app_elsa_360/features/social/presentation/pages/compose_post_page.dart';
import 'package:app_elsa_360/features/billing/domain/entities/pro_feature.dart';
import 'package:app_elsa_360/features/billing/presentation/widgets/billing_texts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';
import '../billing/billing_flow_helpers.dart';

const s = AppStringsEs();

/// Retos en la app completa (`ElsaApp`) a tamaño de teléfono, con la cuenta
/// de Laura (Google, plan Free) y Garmin conectado: su próxima sincronización
/// trae una salida de 27,4 km de hoy. Sin `pumpAndSettle`.
void main() {
  late InMemoryOnboardingLocalDataSource local;
  late FakeChallengesRemoteDataSource remote;

  Future<void> setUpWorld({bool emptyWorld = false}) async {
    local = InMemoryOnboardingLocalDataSource();
    final clubs = FakeClubsRemoteDataSource(latency: Duration.zero);
    remote = FakeChallengesRemoteDataSource(
      latency: Duration.zero,
      emptyWorld: emptyWorld,
      myClubs: () => clubs.memberIds,
    );
    await initTestDependencies(
      onboardingLocal: local,
      clubsRemote: clubs,
      challengesRemote: remote,
      integrationsRemote: FakeIntegrationsRemoteDataSource(
        latency: Duration.zero,
        initial: const {IntegrationProvider.garmin: IntegrationStatus.error},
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

  Future<void> openTab(WidgetTester tester) async {
    await tapText(tester, s.navCommunity);
    await tapText(tester, s.communityChallenges);
    expect(find.byType(ChallengesTab), findsOneWidget);
  }

  Future<void> openChallenge(WidgetTester tester, String name) async {
    await scrollTo(tester, ChallengesTab, find.text(name));
    await tapText(tester, name);
    expect(find.byType(ChallengePage), findsOneWidget);
  }

  /// Abre una pestaña del detalle desde cualquier altura.
  Future<void> openSection(WidgetTester tester, String label) async {
    await tester.drag(find.byType(ChallengePage), const Offset(0, 4000));
    await wait(tester);
    await scrollTo(tester, ChallengePage, find.text(label));
    await tapText(tester, label);
  }

  ElsaRankingRow myRow(WidgetTester tester) => tester.widget(
    find.byWidgetPredicate((w) => w is ElsaRankingRow && w.mine),
  );

  testWidgets('unirse, sumar una salida, celebrar y compartir en el feed', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await openChallenge(tester, 'Rodar 20 km');
    expect(find.text('14 participantes'), findsOneWidget);

    await tapText(tester, s.clubParticipate);
    expect(find.text(s.challengeJoinedToast), findsOneWidget);
    expect(find.text('15 participantes'), findsOneWidget);
    expect(find.text(s.clubParticipate), findsNothing);
    expect(find.text('0 de 20 km'), findsOneWidget);
    await dismissToast(tester);

    await openSection(tester, s.challengeInfo);
    await scrollTo(tester, ChallengePage, find.text(s.challengeSync));
    await tapText(tester, s.challengeSync);
    expect(find.text(s.challengeReached), findsOneWidget);
    expect(find.byType(ElsaCelebration), findsOneWidget);
    expect(
      find.text(s.challengeCelebrationBody('Rodar 20 km', '27,4 km')),
      findsOneWidget,
    );

    await tapText(tester, s.challengeShare);
    expect(find.byType(ComposePostPage), findsOneWidget);
    expect(find.text(s.composeAchievementTitle), findsOneWidget);
    await tapText(tester, s.composePublish);
    expect(find.byType(ComposePostPage), findsNothing);
    await dismissToast(tester);

    // El avance ya está en el detalle, sin recargar, y no se repite.
    await tester.drag(find.byType(ChallengePage), const Offset(0, 4000));
    await wait(tester);
    expect(find.text('27,4 de 20 km'), findsOneWidget);
    expect(find.text(s.challengeReachedBadge), findsOneWidget);
    expect(find.text(s.challengeReached), findsNothing);
    await back(tester);

    await tapText(tester, s.navHome);
    await scrollTo(tester, HomeShellPage, find.text(s.homeFeedMine));
    await tapText(tester, s.homeFeedMine);
    final title = s.challengeShareTitle('Rodar 20 km');
    await scrollTo(tester, HomeShellPage, find.text(title));
    expect(find.text(title), findsOneWidget);
  });

  testWidgets('una salida me sube en el ranking; Premium lo abre completo', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await openChallenge(tester, 'Rodar 100 km');
    expect(find.text('62 de 100 km'), findsOneWidget);
    await openSection(tester, s.challengeRanking);
    final before = myRow(tester).position;
    expect(find.text(s.challengeMyPosition), findsOneWidget);

    await openSection(tester, s.challengeInfo);
    await scrollTo(tester, ChallengePage, find.text(s.challengeSync));
    await tapText(tester, s.challengeSync);
    await dismissToast(tester);
    await openSection(tester, s.challengeRanking);
    expect(myRow(tester).position, lessThan(before));
    expect(myRow(tester).value, '89,4 km');

    await scrollTo(tester, ChallengePage, find.text(s.challengeRankingAll));
    await tapText(tester, s.challengeRankingAll);
    expect(find.text(s.wallTitle(ProFeature.fullRanking)), findsOneWidget);
    await tapText(tester, s.wantPro);
    await buyProAndContinue(tester);
    expect(find.text(s.challengeRankingAll), findsNothing);
    await scrollTo(
      tester,
      ChallengePage,
      find.byKey(const ValueKey('rank-30')),
    );
  });

  testWidgets('salir de un reto pide confirmación', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await tapText(tester, s.challengeMine);
    await openChallenge(tester, 'Rodar 100 km');
    Future<void> leave() async {
      await scrollTo(tester, ChallengePage, find.text(s.challengeLeave));
      await tapText(tester, s.challengeLeave);
      expect(find.text(s.challengeLeaveBody), findsOneWidget);
    }

    await leave();
    await tapText(tester, s.cancel);
    expect(find.text(s.challengeJoined), findsOneWidget);
    await leave();
    await tapText(tester, s.challengeLeaveConfirm);
    expect(find.text(s.challengeLeftToast), findsOneWidget);
    expect(find.text(s.clubParticipate), findsOneWidget);
    await dismissToast(tester);
    await back(tester);
    // Ya no está en «Mis retos».
    expect(find.text('Rodar 100 km'), findsNothing);
  });

  testWidgets('unirse falla: se revierte y avisa', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await openChallenge(tester, 'Rodar 300 km');
    await tapText(tester, s.clubParticipate);
    expect(find.text(s.challengeActionFailed), findsOneWidget);
    expect(find.text(s.clubParticipate), findsOneWidget);
    expect(find.text('5 participantes'), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('filtros: vacío por deporte, limpiar y ordenar', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await tapText(tester, s.challengeSport);
    await tapText(tester, s.challengeSportOption('Running', 0));
    await tapText(tester, s.challengeApply);
    expect(find.text(s.challengeEmptySport('Running')), findsOneWidget);
    await tapText(tester, s.challengeClearFilters);
    expect(find.text('5 salidas de 80 km o más'), findsOneWidget);

    await tapText(tester, s.challengeSort);
    await tapText(tester, s.challengeSortEnding);
    await tapText(tester, s.challengeApply);
    expect(
      tester.widget<ChallengeRow>(find.byType(ChallengeRow).first).challenge.id,
      FakeChallengesRemoteDataSource.quickId,
    );
  });

  testWidgets('uno terminado es de solo lectura', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await tapText(tester, s.challengeFinishedFilter);
    await openChallenge(tester, '3 salidas de 60 km o más');
    expect(find.textContaining(s.challengeReadOnly), findsOneWidget);
    expect(find.text(s.clubParticipate), findsNothing);
    expect(find.text(s.challengeLeave), findsNothing);
  });

  testWidgets('crear un reto del club, editarlo y cerrarlo', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await scrollTo(tester, ChallengesTab, find.text(s.clubCreateChallenge));
    await tapText(tester, s.clubCreateChallenge);
    await tapText(tester, 'Grupeta La Calera');
    expect(find.byType(ChallengeFormPage), findsOneWidget);

    await type(tester, s.clubChallengeDescriptionHint, 'Sumemos en grupo');
    // Salir con cambios avisa.
    await back(tester);
    expect(find.text(s.unsavedTitle), findsOneWidget);
    await tapText(tester, s.unsavedKeep);

    await tapText(tester, s.clubCreateSubmit);
    expect(find.text(s.validationRequired), findsWidgets);
    final now = DateTime.now();
    String two(int v) => '$v'.padLeft(2, '0');
    final day = '${two(now.day)}${two(now.month)}${now.year}';
    await type(tester, s.clubRangeHint, '${day}3112${now.year + 1}');
    await tapText(tester, s.clubDistance);
    await type(tester, s.clubGoalHint(hours: false, meters: false), '750');
    await tapText(tester, s.clubCreateSubmit);
    expect(find.byType(ChallengeFormPage), findsNothing);
    await dismissToast(tester);

    // Sale el primero de la lista.
    await tester.drag(find.byType(ChallengesTab), const Offset(0, 6000));
    await wait(tester);
    await openChallenge(tester, 'Rodar 750 km');
    expect(find.text('Sumemos en grupo'), findsOneWidget);
    await tap(tester, iconButton(s.moreOptions));
    await tapText(tester, s.challengeEdit);
    expect(find.text(s.challengeEditLocked), findsOneWidget);
    await back(tester);

    await tap(tester, iconButton(s.moreOptions));
    await tapText(tester, s.challengeClose);
    expect(find.text(s.challengeCloseTitle), findsOneWidget);
    await tapText(tester, s.challengeCloseConfirm);
    expect(find.text(s.challengeClosedToast), findsOneWidget);
    expect(find.text(s.clubParticipate), findsNothing);
    await dismissToast(tester);
  });

  testWidgets('error con reintento y sin retos', (tester) async {
    await tester.runAsync(() => setUpWorld(emptyWorld: true));
    await signIn(tester);
    remote.failLoads = true;
    await openTab(tester);
    expect(find.text(s.challengeListError), findsOneWidget);
    remote.failLoads = false;
    await tapText(tester, s.retry);
    expect(find.text(s.challengeEmpty), findsOneWidget);
  });

  testWidgets('con movimiento reducido la celebración sale quieta', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openTab(tester);
    await openChallenge(tester, 'Rodar 20 km');
    await tapText(tester, s.clubParticipate);
    await dismissToast(tester);
    await openSection(tester, s.challengeInfo);
    await scrollTo(tester, ChallengePage, find.text(s.challengeSync));
    await tapText(tester, s.challengeSync);
    expect(find.byType(ElsaCelebration), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await wait(tester);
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
      '5 salidas de 80 km o más',
      'Rodar 16.000 km',
      'Rodar 100 km',
      'Rodar 40 h',
      'Rodar 400 km',
      '20.000 m de desnivel',
    ]) {
      await tester.drag(find.byType(ChallengesTab), const Offset(0, 6000));
      await wait(tester);
      await openChallenge(tester, name);
      if (find.text(s.challengeRanking).evaluate().isNotEmpty) {
        for (final tab in [
          s.challengeRanking,
          s.challengeClubs,
          s.challengeInfo,
        ]) {
          await openSection(tester, tab);
        }
      }
      await back(tester);
    }
    expect(tester.takeException(), isNull);
  });
}
