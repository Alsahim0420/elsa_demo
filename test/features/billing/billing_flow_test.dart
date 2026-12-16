import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/app/router/app_routes.dart';
import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:app_elsa_360/features/billing/domain/usecases/billing_usecases.dart';
import 'package:app_elsa_360/features/billing/presentation/pages/checkout_page.dart';
import 'package:app_elsa_360/features/billing/presentation/pages/my_plan_page.dart';
import 'package:app_elsa_360/features/billing/presentation/pages/pro_page.dart';
import 'package:app_elsa_360/features/billing/presentation/pages/restore_page.dart';
import 'package:app_elsa_360/features/events/data/datasources/fake_events_remote_data_source.dart';
import 'package:app_elsa_360/features/events/presentation/pages/event_page.dart';
import 'package:app_elsa_360/features/events/presentation/pages/events_view.dart';
import 'package:app_elsa_360/features/home/presentation/pages/home_shell_page.dart';
import 'package:app_elsa_360/features/home/presentation/widgets/home_top_bar.dart';
import 'package:app_elsa_360/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:app_elsa_360/features/onboarding/data/models/basic_profile_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/onboarding_progress_model.dart';
import 'package:app_elsa_360/features/onboarding/data/models/training_plan_summary_model.dart';
import 'package:app_elsa_360/features/onboarding/domain/entities/integration.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:app_elsa_360/features/profile/domain/repositories/profile_repository.dart';
import 'package:app_elsa_360/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_test_helpers.dart';
import 'billing_flow_helpers.dart';

const s = AppStringsEs();

/// Pagos en la app completa (`ElsaApp`) a tamaño de teléfono, con la cuenta
/// de Laura (Google). Cada prueba elige el caso del simulador de pagos. Sin
/// `pumpAndSettle`: los esqueletos se animan sin fin.
void main() {
  late InMemoryOnboardingLocalDataSource local;
  late FakeBillingRemoteDataSource billing;
  late FakeEventsRemoteDataSource events;

  Future<void> setUpWorld({
    BillingScenario scenario = BillingScenario.freemium,
    List<String> receipts = const [],
  }) async {
    local = InMemoryOnboardingLocalDataSource();
    billing = FakeBillingRemoteDataSource(
      latency: Duration.zero,
      scenario: scenario,
    );
    events = FakeEventsRemoteDataSource(latency: Duration.zero);
    await initTestDependencies(
      onboardingLocal: local,
      billingRemote: billing,
      storePurchases: FakeStorePurchases(receipts: receipts),
      eventsRemote: events,
    );
  }

  Future<void> wait(WidgetTester tester) => billingWait(tester);
  Future<void> tapText(WidgetTester tester, String text) =>
      billingTapText(tester, text);

  Future<void> dismissToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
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

  Finder chip(String label) =>
      find.descendant(of: find.byType(HomeTopBar), matching: find.text(label));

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

  Future<void> openMyPlanFromProfile(WidgetTester tester) async {
    await tapText(tester, s.navProfile);
    await tapText(tester, s.profileEdit);
    expect(find.byType(EditProfilePage), findsOneWidget);
    await scrollTo(tester, EditProfilePage, find.text(s.myPlanEntry));
    await tapText(tester, s.myPlanEntry);
    expect(find.byType(MyPlanPage), findsOneWidget);
  }

  /// Datos personales completos: los eventos oficiales los piden.
  Future<void> completePersonalData(WidgetTester tester) =>
      tester.runAsync(() async {
        final repo = sl<ProfileRepository>();
        final p = repo.current!;
        await repo.save(
          p.copyWith(
            personal: p.personal.copyWith(
              phone: '+57 300 123 4567',
              documentType: () => DocumentType.citizenId,
              documentNumber: '1020345678',
              bloodType: () => BloodType.oPositive,
              emergencyContact: const EmergencyContact(
                name: 'Mario Gómez',
                phone: '+57 311 222 3344',
              ),
            ),
          ),
        );
      });

  Future<void> openEvent(WidgetTester tester, String name) async {
    await tapText(tester, s.navCommunity);
    await tapText(tester, s.communityEvents);
    await scrollTo(tester, EventsView, find.text(name));
    await tapText(tester, name);
    expect(find.byType(EventPage), findsOneWidget);
  }

  Finder payButton() => find.byWidgetPredicate(
    (w) => w is ElsaButton && w.label.startsWith(s.eventPay('').trim()),
  );

  testWidgets('Freemium: chip → Pro → compra → Inicio con Pro', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    expect(chip(s.wantPro), findsOneWidget);

    await billingTap(tester, chip(s.wantPro));
    expect(find.byType(ProPage), findsOneWidget);
    await tapText(tester, s.wantPro);
    expect(find.byType(CheckoutPage), findsOneWidget);
    await payWithCard(tester);
    expect(find.text(s.proResultActiveTitle), findsOneWidget);
    await tapText(tester, s.proBackHome);

    expect(find.byType(CheckoutPage), findsNothing);
    expect(chip(s.proChipPro), findsOneWidget);
    expect(billing.purchases, 1);
  });

  testWidgets('tarjeta rechazada: no da Pro y ofrece otro medio', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await billingTap(tester, chip(s.wantPro));
    await tapText(tester, s.wantPro);
    await payWithCard(tester, card: FakeBilling.cardDeclined);
    expect(find.text(s.proResultDeclinedTitle), findsOneWidget);
    expect(find.text(s.proTryOtherMethod), findsOneWidget);
    await tapText(tester, s.proBackHome);
    expect(chip(s.wantPro), findsOneWidget);
    expect(sl<HasEntitlement>().current.pro, isFalse);
  });

  testWidgets('restaurar desde Mi plan: recupera Pro', (tester) async {
    await tester.runAsync(
      () => setUpWorld(receipts: [FakeBilling.storeReceipt]),
    );
    await signIn(tester);
    await openMyPlanFromProfile(tester);
    expect(find.text(s.tierFreemium), findsWidgets);

    await scrollTo(tester, MyPlanPage, find.text(s.myPlanRestore));
    await tapText(tester, s.myPlanRestore);
    expect(find.byType(RestorePage), findsOneWidget);
    expect(find.text(s.restoreBody), findsOneWidget);
    await billingTap(
      tester,
      find.byWidgetPredicate(
        (w) => w is ElsaButton && w.label == s.restoreAction,
      ),
    );
    expect(find.text(s.restoreDone), findsOneWidget);
    expect(sl<HasEntitlement>().current.pro, isTrue);
    await tapText(tester, s.understood);
    expect(find.byType(RestorePage), findsNothing);
  });

  testWidgets('sin compras en la tienda: lo dice', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openMyPlanFromProfile(tester);
    await scrollTo(tester, MyPlanPage, find.text(s.myPlanRestore));
    await tapText(tester, s.myPlanRestore);
    await billingTap(
      tester,
      find.byWidgetPredicate(
        (w) => w is ElsaButton && w.label == s.restoreAction,
      ),
    );
    expect(find.text(s.restoreNothing), findsOneWidget);
  });

  testWidgets('Mi plan: cancelar pide confirmación y explica hasta cuándo', (
    tester,
  ) async {
    await tester.runAsync(
      () => setUpWorld(scenario: BillingScenario.proMonthly),
    );
    await signIn(tester);
    // Con Pro el chip lleva directo a Mi plan.
    await billingTap(tester, chip(s.proChipPro));
    expect(find.byType(MyPlanPage), findsOneWidget);
    expect(find.text(s.myPlanActive), findsOneWidget);

    await scrollTo(tester, MyPlanPage, find.text(s.myPlanCancelRenewal));
    await tapText(tester, s.myPlanCancelRenewal);
    expect(find.text(s.myPlanCancelTitle), findsOneWidget);
    final endsAt = sl<WatchSubscription>().current!.subscription.endsAt!;
    expect(find.text(s.myPlanCancelMessage(endsAt)), findsOneWidget);

    // «No, seguir con Pro» no cambia nada.
    await tapText(tester, s.myPlanKeepPro);
    expect(find.text(s.myPlanActive), findsOneWidget);

    await tapText(tester, s.myPlanCancelRenewal);
    await tapText(tester, s.myPlanYesCancel);
    expect(find.text(s.myPlanCancelled), findsOneWidget);
    await dismissToast(tester);
    expect(find.text(s.myPlanInactive), findsOneWidget);
    expect(sl<HasEntitlement>().current.pro, isTrue);
  });

  testWidgets('pagar un evento: aprobado inscribe', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await completePersonalData(tester);
    await openEvent(tester, 'Clásica ELSA');

    await billingTap(tester, payButton());
    expect(find.text(s.eventConfirmData), findsOneWidget);
    await tapText(tester, s.eventContinue);
    expect(find.text(s.eventPayApproved), findsOneWidget);
    await tapText(tester, s.close);
    expect(payButton(), findsNothing);
    expect(find.text(s.eventLeave), findsOneWidget);
  });

  testWidgets('pago rechazado: no inscribe y el evento lo muestra', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await completePersonalData(tester);
    await openEvent(tester, 'Rodada de pago rechazado');

    await billingTap(tester, payButton());
    await tapText(tester, s.eventContinue);
    expect(find.text(s.eventPayDeclined), findsOneWidget);
    expect(find.text(s.eventPayRetry), findsOneWidget);
    await tapText(tester, s.close);

    expect(find.text(s.eventPaymentFailedNotice), findsOneWidget);
    expect(payButton(), findsOneWidget);
    expect(find.text(s.eventLeave), findsNothing);
  });

  testWidgets('pago en proceso: no inscribe todavía y el evento lo dice', (
    tester,
  ) async {
    await tester.runAsync(setUpWorld);
    events.payProcessing = true;
    await signIn(tester);
    await completePersonalData(tester);
    await openEvent(tester, 'Clásica ELSA');

    await billingTap(tester, payButton());
    await tapText(tester, s.eventContinue);
    expect(find.text(s.eventPayProcessing), findsOneWidget);
    await tapText(tester, s.close);
    expect(find.text(s.eventPaymentPendingNotice), findsOneWidget);
    expect(find.text(s.eventLeave), findsNothing);
  });

  testWidgets('teléfono pequeño, tema claro y letra grande: sin desbordes', (
    tester,
  ) async {
    await tester.runAsync(
      () => setUpWorld(scenario: BillingScenario.trialEnding),
    );
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await signIn(tester, size: const Size(320, 568));
    await billingTap(tester, find.byType(ElsaThemeToggle));
    expect(
      Theme.of(tester.element(find.byType(HomeShellPage))).brightness,
      Brightness.light,
    );
    // Prueba por terminar: «Elige tu plan» en Inicio.
    expect(find.text(s.proChoosePlan), findsOneWidget);

    // Ventana del chip y los dos primeros pasos de la compra.
    await billingTap(tester, find.byType(ElsaPlanChip));
    expect(find.text(s.proWindowKeepTrial(3)), findsOneWidget);
    await tapText(tester, s.wantPro);
    expect(find.byType(CheckoutPage), findsOneWidget);
    await tapText(tester, s.continueLabel);
    await scrollTo(tester, CheckoutPage, find.text(s.planAnnual));
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.pop();
    await wait(tester);

    // Mi plan en la prueba.
    nav.pushNamed(AppRoutes.myPlan);
    await wait(tester);
    expect(find.byType(MyPlanPage), findsOneWidget);
    await scrollTo(tester, MyPlanPage, find.text(s.myPlanRestore));
    expect(tester.takeException(), isNull);
  });
}
