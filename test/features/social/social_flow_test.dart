import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/presentation/pages/session_detail_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:app_elsa_360/features/social/data/datasources/fake_social_remote_data_source.dart';
import 'package:app_elsa_360/features/social/presentation/pages/athlete_page.dart';
import 'package:app_elsa_360/features/social/presentation/pages/compose_post_page.dart';
import 'package:app_elsa_360/features/social/presentation/pages/discover_page.dart';
import 'package:app_elsa_360/features/social/presentation/pages/post_detail_page.dart';
import 'package:app_elsa_360/features/social/presentation/pages/post_visibility_page.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';

const s = AppStringsEs();

/// Feed social en la app completa (`ElsaApp`) a tamaño de teléfono, con la
/// cuenta de Laura (Google). Sin `pumpAndSettle`: los esqueletos se animan
/// sin fin.
void main() {
  late InMemoryOnboardingLocalDataSource local;
  late FakeSocialRemoteDataSource social;

  Future<void> setUpWorld({bool followsNobody = false}) async {
    local = InMemoryOnboardingLocalDataSource();
    social = FakeSocialRemoteDataSource(
      latency: Duration.zero,
      followsNobody: followsNobody,
    );
    await initTestDependencies(
      billingRemote: FakeBillingRemoteDataSource(
        latency: Duration.zero,
        scenario: BillingScenario.proAnnual,
      ),
      onboardingLocal: local,
      socialRemote: social,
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

  Future<void> dismissToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await wait(tester);
  }

  final input = find.descendant(
    of: find.byType(ElsaChatInput),
    matching: find.byType(TextField),
  );

  Finder iconButton(String label) => find.byWidgetPredicate(
    (w) => w is ElsaIconButton && w.semanticLabel == label,
  );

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

  final feedList = find
      .descendant(
        of: find.byType(HomeShellPage),
        matching: find.byType(CustomScrollView),
      )
      .first;

  Finder card(String title) => find.ancestor(
    of: find.text(title),
    matching: find.byType(ElsaActivityCard),
  );

  /// Baja el feed hasta que aparezca [f].
  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    for (var i = 0; i < 80 && f.evaluate().isEmpty; i++) {
      await tester.drag(feedList, const Offset(0, -400));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.ensureVisible(f.first);
    await wait(tester);
  }

  ElsaReactionBar bar(WidgetTester tester, Finder within) => tester.widget(
    find.descendant(of: within, matching: find.byType(ElsaReactionBar)).first,
  );

  Future<void> openCard(WidgetTester tester, String title) async {
    await scrollTo(tester, find.text(title));
    await tap(tester, find.text(title).first);
    expect(find.byType(PostDetailPage), findsOneWidget);
  }

  testWidgets('el feed carga más al desplazarse, avisa si falla y llega al '
      'fin', (tester) async {
    await tester.runAsync(setUpWorld);
    social.failMore = true;
    await signIn(tester);
    await scrollTo(tester, find.text(s.feedFilterAll));

    await scrollTo(tester, find.text(s.feedMoreError));
    expect(find.text(s.feedEnd), findsNothing);
    social.failMore = false;
    await tapText(tester, s.retry);
    await scrollTo(tester, find.text(s.feedEnd));
    expect(find.text('Rodada 17'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('me gusta en la tarjeta: el mismo conteo en el detalle, y '
      'comentar lo sube en el feed', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    const title = 'Rodada de la mañana';
    await scrollTo(tester, find.text(title));
    expect(bar(tester, card(title)).likes, '3');
    bar(tester, card(title)).onLike!();
    await wait(tester);
    expect(bar(tester, card(title)).likes, '4');
    expect(bar(tester, card(title)).liked, isTrue);

    await openCard(tester, title);
    final detail = find.byType(PostDetailPage);
    expect(bar(tester, detail).likes, '4');

    await tester.enterText(input, '¡Qué vuelta!');
    await tester.pump();
    await tap(tester, iconButton(s.commentSend));
    expect(find.text('¡Qué vuelta!'), findsOneWidget);
    expect(bar(tester, detail).comments, '2');

    await tap(tester, backButton);
    expect(find.byType(PostDetailPage), findsNothing);
    expect(bar(tester, card(title)).comments, '2');
  });

  testWidgets('un me gusta que falla se revierte y avisa', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    const title = 'Subida a Patios';
    await scrollTo(tester, find.text(title));
    bar(tester, card(title)).onLike!();
    await wait(tester);
    expect(bar(tester, card(title)).likes, '7');
    expect(find.text(s.likeFailed), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('compartir una sesión hecha, elegir quién la ve y encontrarla '
      'en «Mi feed»', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await tapText(tester, s.homeStartSession);
    expect(find.byType(SessionDetailPage), findsOneWidget);
    await tapText(tester, s.markDone);
    await dismissToast(tester);
    await tapText(tester, s.composeActivityTitle);
    expect(find.byType(ComposePostPage), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '');
    await tapText(tester, s.composePublish);
    expect(find.text(s.validationRequired), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Mi gran rodada');
    await tester.pump();

    await tapText(tester, s.postVisibility);
    expect(find.byType(PostVisibilityPage), findsOneWidget);
    await tapText(tester, s.visibilityOnlyMeBody);
    await tapText(tester, s.save);
    expect(find.byType(PostVisibilityPage), findsNothing);

    await tapText(tester, s.composePublish);
    expect(find.byType(ComposePostPage), findsNothing);
    await dismissToast(tester);
    await tap(tester, backButton);
    await scrollTo(tester, find.text(s.homeFeedMine));
    await tapText(tester, s.homeFeedMine);
    await scrollTo(tester, find.text('Mi gran rodada'));
    expect(find.text(s.feedFilterAll), findsNothing);
  });

  testWidgets('sin seguidos: descubrir, abrir un perfil y seguir trae sus '
      'actividades al feed', (tester) async {
    await tester.runAsync(() => setUpWorld(followsNobody: true));
    await signIn(tester);
    await scrollTo(tester, find.text(s.feedNoFollowingTitle));
    await tapText(tester, s.discoverTitle);
    expect(find.byType(DiscoverPage), findsOneWidget);

    await tapText(tester, 'Sofía Duarte');
    expect(find.byType(AthletePage), findsOneWidget);
    expect(find.text(s.athletePrivateTitle), findsOneWidget);
    await tap(tester, find.byType(ElsaFollowButton).last);
    expect(find.text(s.athletePrivateTitle), findsNothing);
    expect(find.text('Vuelta al embalse'), findsOneWidget);

    await tap(tester, backButton);
    expect(find.text(s.followingLabel), findsOneWidget);
    await tap(tester, backButton);
    expect(find.text(s.feedNoFollowingTitle), findsNothing);
    await scrollTo(tester, find.text('Vuelta al embalse'));
  });

  testWidgets('dejar de seguir pide confirmación', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await scrollTo(tester, find.text('Rodada de la mañana'));
    await tap(tester, find.text('Ana Restrepo').first);
    expect(find.byType(AthletePage), findsOneWidget);
    await tap(tester, find.byType(ElsaFollowButton));
    expect(find.text(s.unfollowTitle('Ana Restrepo')), findsOneWidget);
    await tapText(tester, s.cancel);
    expect(
      tester.widget<ElsaFollowButton>(find.byType(ElsaFollowButton)).following,
      isTrue,
    );
    await tap(tester, find.byType(ElsaFollowButton));
    await tapText(tester, s.unfollowConfirm);
    expect(
      tester.widget<ElsaFollowButton>(find.byType(ElsaFollowButton)).following,
      isFalse,
    );
  });

  testWidgets('bloquear desde el detalle: confirma, cierra y quita todo lo '
      'suyo del feed', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openCard(tester, 'Rodada de la mañana');
    await tap(tester, iconButton(s.moreOptions));
    await tapText(tester, s.blockPerson('Ana Restrepo'));
    expect(find.text(s.blockTitle('Ana Restrepo')), findsOneWidget);
    await tapText(tester, s.blockConfirm);
    expect(find.byType(PostDetailPage), findsNothing);
    expect(find.text(s.blocked), findsOneWidget);
    expect(find.text('Ana Restrepo'), findsNothing);
    expect(find.text('Rodada de la mañana'), findsNothing);
    await dismissToast(tester);
  });

  testWidgets('reportar y ocultar con «Deshacer»', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openCard(tester, 'Rodada de la mañana');
    await tap(tester, iconButton(s.moreOptions));
    await tapText(tester, s.postReport);
    expect(find.text(s.reportTitle), findsOneWidget);
    await tapText(tester, s.reportSpam);
    await tapText(tester, s.reportSend);
    expect(social.reports, hasLength(1));
    await dismissToast(tester);

    await tap(tester, iconButton(s.moreOptions));
    await tapText(tester, s.postHide);
    expect(find.byType(PostDetailPage), findsNothing);
    expect(find.text('Rodada de la mañana'), findsNothing);
    await tester.tap(find.text(s.undo));
    await wait(tester);
    expect(find.text('Rodada de la mañana'), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('teléfono pequeño, tema claro y letra grande: sin desbordes', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await signIn(tester, size: const Size(320, 568));
    await tap(tester, find.byType(ElsaThemeToggle));
    await scrollTo(tester, find.text('1.000 km en el año'));
    await openCard(tester, 'Subida a Patios');
    await tap(tester, iconButton(s.moreOptions));
    await tapText(tester, s.postReport);
    await tapText(tester, s.cancel);
    await tap(tester, find.text('Carlos Ríos').last);
    expect(find.byType(AthletePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
