import 'package:app_elsa_360/app/app.dart';
import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:app_elsa_360/features/billing/domain/entities/pro_feature.dart';
import 'package:app_elsa_360/features/billing/presentation/widgets/billing_texts.dart';
import 'package:app_elsa_360/features/club_elsa/data/datasources/club_elsa_remote_data_source.dart';
import 'package:app_elsa_360/features/club_elsa/data/datasources/fake_club_elsa_remote_data_source.dart';
import 'package:app_elsa_360/features/club_elsa/domain/entities/club_store.dart';
import 'package:app_elsa_360/features/club_elsa/domain/repositories/club_elsa_repository.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/club_balance/club_balance_bloc.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/pages/cart_page.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/pages/club_elsa_tab.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/pages/club_ranking_page.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/pages/order_page.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/pages/orders_page.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/pages/points_history_page.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/pages/product_page.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/pages/referrals_page.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/pages/store_page.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/widgets/club_elsa_texts.dart';
import 'package:app_elsa_360/features/goals/domain/repositories/goals_repository.dart';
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
import '../billing/billing_flow_helpers.dart';

const s = AppStringsEs();

/// Compartir que anota lo que se envió.
class _RecordingShare implements ReferralShare {
  final sent = <String>[];

  @override
  Future<bool> share(String text) async {
    sent.add(text);
    return true;
  }
}

/// Club ELSA en la app completa (`ElsaApp`) a 390 × 844, con la cuenta de
/// Laura (Google) en el nivel 2 del simulador. Sin `pumpAndSettle`: los
/// esqueletos se animan sin fin.
void main() {
  late InMemoryOnboardingLocalDataSource local;
  late FakeClubElsaRemoteDataSource club;

  Future<void> setUpWorld({bool pro = true, ReferralShare? share}) async {
    local = InMemoryOnboardingLocalDataSource();
    club = FakeClubElsaRemoteDataSource(latency: Duration.zero);
    await initTestDependencies(
      onboardingLocal: local,
      billingRemote: FakeBillingRemoteDataSource(
        latency: Duration.zero,
        scenario: pro ? BillingScenario.proAnnual : BillingScenario.freemium,
      ),
      clubElsaRemote: club,
      referralShare: share,
    );
  }

  Future<void> wait(WidgetTester tester) => billingWait(tester);
  Future<void> tapText(WidgetTester tester, String text) =>
      billingTapText(tester, text);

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

  /// Pestaña Club ELSA de la barra de 6 destinos.
  Future<void> openClub(WidgetTester tester) async {
    await billingTap(
      tester,
      find.descendant(
        of: find.byType(ElsaBottomNav),
        matching: find.text(s.navClub),
      ),
    );
    expect(find.byType(ClubElsaTab), findsOneWidget);
  }

  Future<void> openFromClub(WidgetTester tester, String label) async {
    await scrollTo(tester, ClubElsaTab, find.text(label));
    await tapText(tester, label);
  }

  testWidgets('Club desde la barra: sesión hecha suma y se ve el lote por '
      'vencer', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    expect(
      tester.widget<ElsaBottomNav>(find.byType(ElsaBottomNav)).destinations,
      hasLength(6),
    );
    await openClub(tester);
    expect(find.text('8.500'), findsOneWidget);
    expect(find.text(s.clubElsaExpiringNotice(150, 7)), findsOneWidget);

    // Otra función avisa que se hizo la sesión: el Club pide el saldo.
    await tester.runAsync(
      () => sl<GoalsRepository>().markSessionDone('sesion-hoy'),
    );
    await wait(tester);
    // +10 de la sesión (y +200 si con ella se cumplió un reto).
    final now = sl<ClubBalanceBloc>().state.balance!.spendable;
    expect(now, greaterThanOrEqualTo(8510));
    expect(find.text(s.clubElsaNumber(now)), findsOneWidget);
    expect(find.text('8.500'), findsNothing);

    await openFromClub(tester, s.clubElsaSeeHistory);
    expect(find.byType(PointsHistoryPage), findsOneWidget);
    await tapText(tester, s.clubElsaTabExpiring);
    expect(find.textContaining(s.clubElsaDaysLeft(7)), findsOneWidget);
  });

  testWidgets('compra mixta: puntos y dinero, luego pedir la devolución '
      'de un pedido entregado', (tester) async {
    await tester.runAsync(setUpWorld);
    await signIn(tester);
    await openClub(tester);
    await openFromClub(tester, s.clubElsaStore);
    expect(find.byType(StorePage), findsOneWidget);

    await scrollTo(tester, StorePage, find.text('Jersey ELSA 2026'));
    await tapText(tester, 'Jersey ELSA 2026');
    expect(find.byType(ProductPage), findsOneWidget);
    await scrollTo(tester, ProductPage, find.text('L'));
    await tapText(tester, 'L');
    await scrollTo(tester, ProductPage, find.text(s.storeAddToCart));
    await tapText(tester, s.storeAddToCart);
    await tester.pump(const Duration(seconds: 5));
    Navigator.of(tester.element(find.byType(ProductPage))).pop();
    await wait(tester);
    await tapText(tester, s.storeSeeCart(1));
    expect(find.byType(CartPage), findsOneWidget);

    // Jersey Pro nivel 2: 6.804 puntos y $ 102.060.
    expect(find.text(s.cartPay(102060)), findsOneWidget);
    await tapText(tester, s.cartPay(102060));
    await tapText(tester, s.cartConfirmYes);
    expect(find.text(s.cartPaidTitle), findsOneWidget);
    expect(sl<ClubElsaRepository>().balance!.spendable, 8500 - 6804);

    await tapText(tester, s.cartSeeOrder);
    expect(find.byType(OrderPage), findsOneWidget);
    expect(find.text(s.orderStatus(OrderStatus.paid)), findsWidgets);
    Navigator.of(tester.element(find.byType(OrderPage))).pop();
    await wait(tester);

    // Pedido entregado hace 2 días: se puede devolver.
    await billingTap(
      tester,
      find.byWidgetPredicate(
        (w) => w is ElsaIconButton && w.semanticLabel == s.ordersTitle,
      ),
    );
    expect(find.byType(OrdersPage), findsOneWidget);
    await scrollTo(tester, OrdersPage, find.textContaining('1042'));
    await billingTap(tester, find.textContaining('1042').first);
    expect(find.byType(OrderPage), findsOneWidget);
    await scrollTo(tester, OrderPage, find.text(s.orderRequestReturn));
    await tapText(tester, s.orderRequestReturn);
    expect(find.byType(OrderReturnPage), findsOneWidget);
    await tapText(tester, s.returnReason(ReturnReason.sizeDoesNotFit));
    await scrollTo(tester, OrderReturnPage, find.text(s.returnSend));
    await tapText(tester, s.returnSend);
    await tapText(tester, s.returnConfirmYes);
    expect(find.byType(OrderPage), findsOneWidget);
    expect(find.text(s.orderStatus(OrderStatus.returnRequested)), findsWidgets);
  });

  testWidgets('ranking como Freemium: top 3 y el muro Pro', (tester) async {
    await tester.runAsync(() => setUpWorld(pro: false));
    await signIn(tester);
    await openClub(tester);
    await openFromClub(tester, s.clubElsaRanking);
    expect(find.byType(ClubRankingPage), findsOneWidget);
    expect(find.byType(ElsaRankingRow), findsNWidgets(4));
    await scrollTo(tester, ClubRankingPage, find.text(s.clubElsaKnowPro));
    await tapText(tester, s.clubElsaKnowPro);
    expect(find.text(s.wallTitle(ProFeature.fullRanking)), findsOneWidget);
  });

  testWidgets('referidos: comparte el enlace con el código', (tester) async {
    final share = _RecordingShare();
    await tester.runAsync(() => setUpWorld(share: share));
    await signIn(tester);
    await openClub(tester);
    await openFromClub(tester, s.clubElsaInvite);
    expect(find.byType(ReferralsPage), findsOneWidget);
    expect(find.text('elsa360.com/r/LAURA7Q'), findsOneWidget);
    await scrollTo(tester, ReferralsPage, find.text(s.clubElsaShareLink));
    await tapText(tester, s.clubElsaShareLink);
    expect(share.sent.single, contains('LAURA7Q'));
  });
}
