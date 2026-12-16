import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/auth/presentation/pages/login_page.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/home/data/datasources/fake_home_remote_data_source.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/home/presentation/widgets/home_top_bar.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/basic_profile.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/social/data/datasources/fake_social_remote_data_source.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';

const s = AppStringsEs();

void main() {
  late InMemoryOnboardingLocalDataSource local;
  late FakeGoalsRemoteDataSource goals;
  late FakeHomeRemoteDataSource home;
  late FakeSocialRemoteDataSource social;

  /// Dependencias nuevas (con tiempo real: `sl.reset` cierra los blocs
  /// anteriores).
  Future<void> setUpWorld({String? activeGoalId = 'g-medellin'}) async {
    local = InMemoryOnboardingLocalDataSource();
    goals = FakeGoalsRemoteDataSource(
      latency: Duration.zero,
      activeGoalId: activeGoalId,
    );
    home = FakeHomeRemoteDataSource(latency: Duration.zero);
    social = FakeSocialRemoteDataSource(latency: Duration.zero);
    await initTestDependencies(
      onboardingLocal: local,
      goalsRemote: goals,
      billingRemote: FakeBillingRemoteDataSource(
        latency: Duration.zero,
        scenario: BillingScenario.trial,
      ),
      homeRemote: home,
      socialRemote: social,
    );
  }

  /// Deja correr blocs y transiciones (sin `pumpAndSettle`: los esqueletos
  /// del feed social se animan sin fin).
  Future<void> wait(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text).last;
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await wait(tester);
  }

  /// Cuenta de Google con el onboarding hecho: entra directo a Inicio.
  Future<void> signIn(WidgetTester tester) async {
    useTallScreen(tester);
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

  testWidgets('con objetivo: Inicio con datos, MI FEED y navegación '
      'inferior', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);

    // Prueba de 7 días con 5 por delante (simulador de pagos).
    expect(find.text(s.proChipTrial(5)), findsOneWidget);
    expect(
      find.descendant(of: find.byType(HomeTopBar), matching: find.text('7')),
      findsOneWidget,
    );
    expect(find.text(s.homeCountdownOverline.toUpperCase()), findsOneWidget);
    expect(find.text('Maratón de Medellín'), findsOneWidget);
    expect(find.text(s.homeProgress), findsOneWidget);
    expect(find.text(s.homeStartSession), findsOneWidget);
    expect(find.text('Gran Fondo Medellín'), findsOneWidget);
    expect(find.text(s.homeEventBody(12)), findsOneWidget);
    expect(
      find.text('¡Vamos con todo! Vas al día con tu plan…'),
      findsOneWidget,
    );
    expect(find.text(s.homeTrouble), findsNothing);

    await tapText(tester, s.homeFeedMine);
    expect(find.text('Mi rodada larga'), findsOneWidget);
    expect(find.text(s.feedFilterAll), findsNothing);

    await tapText(tester, s.navCoach);
    expect(find.text(s.coachTeamTitle), findsOneWidget);
    expect(find.text('Maratón de Medellín'), findsNothing);

    await tapText(tester, s.navCommunity);
    expect(find.text(s.clubsMine), findsOneWidget);

    await tapText(tester, s.navTraining);
    expect(find.text(s.trainingCardTitle), findsOneWidget);

    // «Hablar con coach» abre la conversación con el coach.
    await tapText(tester, s.navHome);
    await tapText(tester, s.homeTalkToCoach);
    expect(find.text('Mateo Restrepo · Coach IA'), findsOneWidget);
  });

  testWidgets('cuenta nueva: «Primeros pasos» y «Definir objetivo» abre la '
      'puerta del objetivo', (tester) async {
    await tester.runAsync(() => setUpWorld(activeGoalId: null));
    await signIn(tester);

    expect(find.text(s.gettingStartedTitle), findsOneWidget);
    expect(find.text(s.homeGoalTitle), findsOneWidget);
    expect(find.text(s.homeCountdownOverline.toUpperCase()), findsNothing);
    expect(find.text(s.homeStartSession), findsNothing);

    await tapText(tester, s.homeDefineGoal);
    expect(find.text(s.goalGateTitle), findsOneWidget);
  });

  testWidgets('salir: menú del avatar → Cerrar sesión → Entrada', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(HomeTopBar),
        matching: find.byType(ElsaAvatar),
      ),
    );
    await wait(tester);
    expect(find.text(s.menuMyProfile), findsOneWidget);
    expect(find.text(s.menuSettings), findsOneWidget);

    await tester.tap(find.text(s.menuSignOut));
    await wait(tester);
    expect(find.text(s.signOutMessage), findsOneWidget);
    await tester.tap(find.text(s.signOutConfirm).last);
    await wait(tester);
    await settle(tester);

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(HomeShellPage), findsNothing);
  });

  testWidgets('error parcial y en el feed: aviso, deslizar para refrescar '
      'y «Reintentar»', (tester) async {
    await tester.runAsync(setUpWorld);
    home.failHighlights = true;
    social.failLoads = true;
    await signIn(tester);

    expect(find.text(s.homeTrouble), findsOneWidget);
    expect(find.text(s.homeCoachOverline.toUpperCase()), findsNothing);
    expect(find.text('Maratón de Medellín'), findsOneWidget);
    expect(find.text(s.homeFeedError), findsOneWidget);

    home.failHighlights = false;
    await tester.fling(
      find.byType(CustomScrollView).first,
      const Offset(0, 400),
      1000,
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text(s.homeTrouble), findsNothing);
    expect(find.text(s.homeCoachOverline.toUpperCase()), findsOneWidget);
    // El feed social sigue fallando.
    expect(find.text(s.homeFeedError), findsOneWidget);

    social.failLoads = false;
    await tapText(tester, s.retry);
    expect(find.text(s.homeFeedError), findsNothing);
    expect(find.text('Rodada de la mañana'), findsOneWidget);
  });
}
