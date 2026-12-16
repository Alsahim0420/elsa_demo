import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/goals/data/datasources/gpx_file_source.dart';
import 'package:app_elsa_360/features/goals/presentation/pages/goal_detail_page.dart';
import 'package:app_elsa_360/features/goals/presentation/pages/own_race_page.dart';
import 'package:app_elsa_360/features/goals/presentation/pages/race_plan_entry_page.dart';
import 'package:app_elsa_360/features/goals/presentation/pages/race_plan_page.dart';
import 'package:app_elsa_360/features/goals/presentation/pages/race_plan_setup_page.dart';
import 'package:app_elsa_360/features/goals/presentation/pages/session_detail_page.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/basic_profile.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/billing/domain/entities/pro_feature.dart';
import 'package:app_elsa_360/features/billing/presentation/widgets/billing_texts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';
import '../billing/billing_flow_helpers.dart';
import '../onboarding/onboarding_test_helpers.dart';
import 'goals_test_helpers.dart' show pickedGpx;

const s = AppStringsEs();

void main() {
  late OnboardingWorld world;

  setUp(() async {
    world = OnboardingWorld();
    await world.restart();
  });

  /// Deja correr blocs y transiciones (sin `pumpAndSettle`: hay
  /// animaciones infinitas en los esqueletos).
  Future<void> wait(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    await settle(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text).last;
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await wait(tester);
  }

  /// Cuenta de Google con todo el onboarding hecho («Mantener la forma»,
  /// 62 kg): entra directo a Inicio y abre la pestaña Entreno.
  Future<void> openTraining(WidgetTester tester) async {
    useTallScreen(tester);
    await tester.runAsync(
      () => world.local.write(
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
    await tester.tap(find.text(s.navTraining));
    await wait(tester);
    expect(find.text(s.trainingCardTitle), findsOneWidget);
  }

  /// Deja terminar los avisos emergentes (4 s).
  Future<void> drainToasts(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
  }

  testWidgets('catálogo: buscar, detalle y ranking, reemplazar el plan, '
      'datos del plan, vista previa Freemium y plan Pro', (tester) async {
    await openTraining(tester);

    await tapText(tester, s.findGoal);
    expect(find.text(s.goalGateTitle), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'xyz');
    await wait(tester);
    expect(find.text(s.goalNoResults), findsOneWidget);
    expect(find.text(s.goalCreate('xyz')), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'medellin');
    await wait(tester);
    await tapText(tester, 'Maratón de Medellín');
    await tapText(tester, s.continueLabel);
    expect(find.byType(GoalDetailPage), findsOneWidget);
    expect(find.text(s.proposedByElsa), findsOneWidget);
    expect(find.text('42K'), findsOneWidget);

    await tapText(tester, s.tabRanking);
    expect(find.text(s.rankingRow(1, 'Valentina Ríos')), findsOneWidget);
    expect(find.text(s.rankingRow(3, s.you)), findsOneWidget);
    await tapText(tester, s.tabInfo);

    await tapText(tester, s.joinGoal);
    expect(find.text(s.replaceTitle), findsOneWidget);
    expect(find.text(s.replaceMessage('Mantener la forma')), findsOneWidget);
    await tapText(tester, s.replaceConfirm);
    expect(find.byType(RacePlanSetupPage), findsOneWidget);
    expect(find.text(s.routeCatalogGpx), findsOneWidget);
    expect(find.text(s.routeProfileTitle), findsOneWidget);
    expect(find.text('62 kg', findRichText: true), findsOneWidget);

    await tapText(tester, s.generateMyPlan);
    expect(find.byType(RacePlanPage), findsOneWidget);
    expect(find.text(s.myPlanPreview.toUpperCase()), findsOneWidget);
    expect(find.text(s.freeNoFueling), findsOneWidget);
    expect(find.text(s.hydrationTitle), findsNothing);

    await tapText(tester, s.becomePremium);
    expect(find.text(s.wallTitle(ProFeature.racePlans)), findsOneWidget);
    await tapText(tester, s.wantPro);
    await buyProAndContinue(tester);
    await drainToasts(tester);
    expect(find.text(s.myPlanNormal.toUpperCase()), findsOneWidget);
    expect(find.text(s.milestonesTitle.toUpperCase()), findsNothing);
    await tapText(tester, s.tabAll);
    expect(find.textContaining(s.hydrationTitle), findsWidgets);
    expect(find.text(s.regeneratePlan(3, 3)), findsOneWidget);
    await tapText(tester, s.regeneratePlan(3, 3));
    expect(find.text(s.regeneratePlan(2, 3)), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('sesiones: Pro para reprogramar; saltada → hecha → '
      'deshacer', (tester) async {
    await openTraining(tester);

    await tapText(tester, s.todaySession);
    expect(find.byType(SessionDetailPage), findsOneWidget);
    expect(find.text(s.sessionTitle('ciclismo', 60)), findsOneWidget);
    expect(find.text(s.tss(210)), findsOneWidget);
    expect(find.byType(ElsaSessionProfile), findsNWidgets(3));

    await tapText(tester, s.reschedule);
    expect(find.text(s.wallTitle(ProFeature.planAdjustments)), findsOneWidget);
    await tapText(tester, s.wantPro);
    // Compra y vuelve a reprogramar, donde iba.
    await buyProAndContinue(tester);
    expect(find.text(s.rescheduleTitle), findsOneWidget);
    await tapText(tester, s.moveSession);
    expect(find.text(s.validationDayRequired), findsOneWidget);
    final free = find.byWidgetPredicate(
      (w) => w is ElsaChip && w.onSelected != null,
    );
    if (free.evaluate().isNotEmpty) {
      await tester.tap(free.first);
      await wait(tester);
      await tapText(tester, s.moveSession);
      expect(find.text(s.sessionMoved), findsOneWidget);
    } else {
      await tester.tap(find.byTooltip(s.close).last);
      await wait(tester);
    }
    await drainToasts(tester);

    Navigator.of(tester.element(find.byType(SessionDetailPage))).pop();
    await wait(tester);
    expect(find.byType(HomeShellPage), findsOneWidget);

    await tapText(tester, s.sessionSkipped);
    expect(find.text(s.skippedTitle), findsOneWidget);
    expect(find.text(s.noSkipReason), findsOneWidget);
    await tapText(tester, s.markDone);
    expect(find.text(s.sessionMarkedDone), findsOneWidget);
    expect(find.text(s.undo72h), findsWidgets);
    await tapText(tester, s.undo72h);
    expect(find.text(s.sessionUndone), findsOneWidget);
    expect(find.text(s.skippedTitle), findsOneWidget);
    await drainToasts(tester);
  });

  testWidgets('mi propia carrera: rutas propuestas, GPX y evento guardado', (
    tester,
  ) async {
    await openTraining(tester);
    await tapText(tester, s.racePlanTitle);
    expect(find.byType(RacePlanEntryPage), findsOneWidget);
    await tapText(tester, s.ownRace);
    expect(find.byType(OwnRacePage), findsOneWidget);

    await tapText(tester, s.save);
    expect(find.text(s.validationRequired), findsWidgets);

    await tester.enterText(find.byType(TextField).at(0), 'Gran Fondo Oriente');
    await tapText(tester, s.searchRoute);
    expect(find.text(s.proposedRoutes), findsOneWidget);
    await tapText(tester, 'Ruta corta');
    expect(find.text('80'), findsOneWidget);
    expect(find.text(s.routeProfileTitle), findsOneWidget);

    (sl<GpxFileSource>() as FakeGpxFileSource).next = pickedGpx(timed: true);
    await tapText(tester, s.addGpx);
    expect(find.text(s.gpxFromActivity), findsOneWidget);

    (sl<GpxFileSource>() as FakeGpxFileSource).next = pickedGpx(
      elevation: false,
    );
    await tapText(tester, s.addGpx);
    expect(find.text(s.routeNoProfile), findsOneWidget);
    expect(find.text(s.gpxNoElevation), findsOneWidget);

    final nextYear = '${DateTime.now().year + 1}';
    await tapText(tester, nextYear);
    await tester.enterText(find.byType(TextField).at(2), '0600');
    await wait(tester);
    expect(find.text('06:00'), findsOneWidget);

    await tapText(tester, s.save);
    expect(find.text(s.raceSaved), findsOneWidget);
    expect(find.text(s.eventInWeek), findsOneWidget);
    expect(find.text(s.weekTitle), findsOneWidget);
    await tapText(tester, s.seeMyRacePlan);
    expect(find.byType(RacePlanPage), findsOneWidget);
    expect(find.text('Gran Fondo Oriente'), findsWidgets);
  });
}
