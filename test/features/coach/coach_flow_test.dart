import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/coach/data/datasources/fake_coach_remote_data_source.dart';
import 'package:app_elsa_360/features/coach/presentation/pages/coach_chat_page.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/presentation/pages/session_detail_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:app_elsa_360/features/billing/domain/entities/pro_feature.dart';
import 'package:app_elsa_360/features/billing/presentation/widgets/billing_texts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';
import '../billing/billing_flow_helpers.dart';

const s = AppStringsEs();

/// Coach IA en la app completa (`ElsaApp`) a tamaño de teléfono, con la
/// cuenta de Laura (Google). Sin `pumpAndSettle`: los tres puntos del coach
/// y los esqueletos se animan sin fin.
void main() {
  late InMemoryOnboardingLocalDataSource local;
  late FakeCoachRemoteDataSource coach;

  Future<void> setUpWorld({bool pro = true}) async {
    local = InMemoryOnboardingLocalDataSource();
    coach = FakeCoachRemoteDataSource(
      latency: Duration.zero,
      openLatency: Duration.zero,
    );
    await initTestDependencies(
      onboardingLocal: local,
      coachRemote: coach,
      goalsRemote: FakeGoalsRemoteDataSource(
        latency: Duration.zero,
        activeGoalId: 'g-medellin',
      ),
      billingRemote: FakeBillingRemoteDataSource(
        latency: Duration.zero,
        scenario: pro ? BillingScenario.proAnnual : BillingScenario.freemium,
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

  ElsaIconButton sendButton(WidgetTester tester) =>
      tester.widget<ElsaIconButton>(iconButton(s.coachSend));

  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(input, text);
    await tester.pump();
    await tap(tester, iconButton(s.coachSend));
  }

  final backButton = find
      .descendant(
        of: find.byType(ElsaTitleBar),
        matching: find.byType(ElsaIconButton),
      )
      .first;

  Future<void> signIn(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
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

  Future<void> chooseStyle(WidgetTester tester) async {
    expect(find.text(s.coachStyleTitle), findsOneWidget);
    expect(sendButton(tester).onPressed, isNull);
    await tapText(tester, s.coachStyleTechnical);
    await tapText(tester, s.coachStyleConfirm);
    expect(find.text(s.coachStyleTitle), findsNothing);
    expect(find.textContaining('Soy Mateo Restrepo'), findsOneWidget);
  }

  /// Pestaña Coach → Mateo → estilo Técnico.
  Future<void> openCoach(WidgetTester tester) async {
    await tapText(tester, s.navCoach);
    expect(find.text(s.coachTeamTitle), findsOneWidget);
    expect(find.text('Valentina Ríos'), findsOneWidget);
    await tapText(tester, 'Mateo Restrepo');
    expect(find.text('Mateo Restrepo · Coach IA'), findsOneWidget);
    await chooseStyle(tester);
  }

  testWidgets('abrir el coach, enviar y ver la respuesta completa', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openCoach(tester);
    expect(find.text(s.coachHealthDisclaimer), findsOneWidget);

    // Sin texto no se puede enviar.
    expect(sendButton(tester).onPressed, isNull);
    await tester.enterText(input, '   ');
    await tester.pump();
    expect(sendButton(tester).onPressed, isNull);

    await send(tester, '¿Cómo voy esta semana?');
    expect(find.text('¿Cómo voy esta semana?'), findsOneWidget);
    expect(
      find.text(
        'Mañana toca rodaje suave de 60 min en zona 2. Si las piernas '
        'siguen cargadas, cámbialo por descanso.',
      ),
      findsOneWidget,
    );
    expect(find.byType(ElsaTypingIndicator), findsNothing);
    expect(tester.widget<TextField>(input).controller!.text, isEmpty);

    // Muy largo: aviso y sin enviar.
    await tester.enterText(input, 'a' * 1001);
    await tester.pump();
    expect(find.text(s.coachTooLong(1000)), findsOneWidget);
    expect(sendButton(tester).onPressed, isNull);

    // Tema claro: la conversación se sigue viendo entera.
    await tap(tester, find.byType(ElsaThemeToggle).last);
    expect(
      Theme.of(tester.element(find.byType(ElsaChatInput))).brightness,
      Brightness.light,
    );
    expect(find.text('¿Cómo voy esta semana?'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Volver a «Tu equipo».
    await tap(tester, backButton);
    expect(find.text(s.coachTeamTitle), findsOneWidget);
  });

  testWidgets('tocar una sugerencia rápida la envía', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openCoach(tester);

    await tap(tester, find.text('¿Cómo voy esta semana?'));
    expect(find.text('¿Cómo voy esta semana?'), findsOneWidget);
    expect(find.textContaining('rodaje suave de 60 min'), findsOneWidget);
    // Las sugerencias eran del saludo: ya no se ven.
    expect(find.byType(ElsaChatSuggestions), findsNothing);
  });

  testWidgets('aceptar una propuesta cambia la sesión de hoy en Entreno', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await tapText(tester, s.navTraining);
    expect(find.textContaining('60 min'), findsWidgets);

    // «Hablar con coach» de Inicio entra directo a la conversación.
    await tapText(tester, s.navHome);
    await tapText(tester, s.homeTalkToCoach);
    await chooseStyle(tester);
    await tap(tester, find.text('¿Puedo suavizar la sesión de hoy?'));

    expect(find.text(s.coachProposalSoften), findsOneWidget);
    expect(find.text(s.coachTss(210)), findsOneWidget);
    expect(find.text(s.coachTss(158)), findsOneWidget);
    await tapText(tester, s.coachConfirm);
    expect(find.text(s.coachApplied), findsOneWidget);
    expect(find.text(s.coachSoftened), findsOneWidget);
    await dismissToast(tester);

    await tap(tester, backButton);
    await tapText(tester, s.navTraining);
    expect(find.textContaining('45 min'), findsWidgets);
  });

  testWidgets('reenviar tras un error a mitad de la respuesta', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openCoach(tester);

    await send(tester, 'provoca un error');
    expect(find.text(s.coachSendFailed), findsOneWidget);
    expect(find.textContaining('Estoy revisando'), findsNothing);

    await tapText(tester, s.coachResend);
    expect(find.text(s.coachSendFailed), findsNothing);
    expect(find.textContaining('últimas sesiones'), findsOneWidget);
    expect(find.text('provoca un error'), findsOneWidget);
  });

  testWidgets('sin conexión y rechazado: avisos sin «Reenviar»', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openCoach(tester);

    await send(tester, 'estoy offline');
    expect(find.text(s.coachUnavailable), findsOneWidget);
    expect(find.text(s.coachResend), findsNothing);

    await send(tester, 'algo prohibido');
    expect(find.text(s.coachSendFailed), findsOneWidget);
    expect(find.text(s.coachResend), findsNothing);
  });

  testWidgets('Freemium: cupo agotado, muro Pro y compra', (tester) async {
    await tester.runAsync(() => setUpWorld(pro: false));
    await signIn(tester);
    await openCoach(tester);

    await send(tester, 'hola');
    expect(find.text(s.coachQuotaFree), findsOneWidget);
    expect(find.text(s.coachQuotaBack), findsOneWidget);
    await tester.enterText(input, 'otra pregunta');
    await tester.pump();
    expect(sendButton(tester).onPressed, isNull);

    await tapText(tester, s.wantPro);
    expect(find.text(s.wallTitle(ProFeature.coachMessages)), findsOneWidget);
    await tapText(tester, s.wantPro);
    await buyProAndContinue(tester);
    expect(find.text(s.coachQuotaFree), findsNothing);
    expect(find.text(s.coachPremiumStarted), findsOneWidget);
    expect(sendButton(tester).onPressed, isNotNull);
    await dismissToast(tester);
  });

  testWidgets('receta sin Pro abre «Recetas a tu medida»', (tester) async {
    await tester.runAsync(() => setUpWorld(pro: false));
    await signIn(tester);
    await openCoach(tester);

    await send(tester, 'Dame una receta');
    expect(find.text(s.coachRecipesTitle), findsOneWidget);
    await tapText(tester, s.maybeLater);
    expect(find.text(s.coachRecipesTitle), findsNothing);
  });

  testWidgets('menú ⋯: borrar el historial (error y luego bien)', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openCoach(tester);
    await send(tester, '¿Cómo voy?');

    coach.failDelete = true;
    await tap(tester, iconButton(s.coachMoreOptions));
    await tapText(tester, s.coachDeleteHistory);
    expect(find.text(s.coachDeleteTitle), findsOneWidget);
    await tapText(tester, s.coachDeleteConfirm);
    expect(find.text(s.coachDeleteFailed), findsOneWidget);

    coach.failDelete = false;
    await tapText(tester, s.coachDeleteConfirm);
    expect(find.text(s.coachDeleteTitle), findsNothing);
    expect(find.text('¿Cómo voy?'), findsNothing);
    expect(find.text(s.coachStyleTitle), findsOneWidget);
    await dismissToast(tester);
  });

  testWidgets('desde una sesión: «Hablar con coach» abre la conversación', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await tapText(tester, s.navTraining);
    await tapText(tester, s.seeDetails);
    expect(find.byType(SessionDetailPage), findsOneWidget);
    // «Hablar con coach» aparece en una sesión omitida.
    await tapText(tester, s.skipSession);
    await dismissToast(tester);

    await tapText(tester, s.talkToCoach);
    expect(find.byType(CoachChatPage), findsOneWidget);
    await chooseStyle(tester);
    await tap(tester, find.text('Quiero mover la sesión'));
    expect(find.text(s.coachProposalMove), findsOneWidget);

    await tap(tester, backButton);
    expect(find.byType(SessionDetailPage), findsOneWidget);
  });
}
