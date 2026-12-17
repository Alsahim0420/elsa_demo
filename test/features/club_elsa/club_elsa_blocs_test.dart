import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:app_elsa_360/features/billing/domain/repositories/billing_repository.dart';
import 'package:app_elsa_360/features/club_elsa/data/datasources/club_elsa_remote_data_source.dart';
import 'package:app_elsa_360/features/club_elsa/data/datasources/fake_club_elsa_remote_data_source.dart';
import 'package:app_elsa_360/features/club_elsa/domain/entities/club_elsa.dart';
import 'package:app_elsa_360/features/club_elsa/domain/entities/club_elsa_failure.dart';
import 'package:app_elsa_360/features/club_elsa/domain/entities/club_store.dart';
import 'package:app_elsa_360/features/club_elsa/domain/repositories/club_elsa_repository.dart';
import 'package:app_elsa_360/features/club_elsa/domain/services/club_elsa_rules.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/cart/cart_bloc.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/club_balance/club_balance_bloc.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/club_ranking/club_ranking_bloc.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/club_status.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/level_benefits/level_benefits_bloc.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/missed_points/missed_points_bloc.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/order/order_bloc.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/points_history/points_history_bloc.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/product/product_bloc.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/race_bonus/race_bonus_bloc.dart';
import 'package:app_elsa_360/features/club_elsa/presentation/bloc/referrals/referrals_bloc.dart';
import 'package:app_elsa_360/features/goals/domain/repositories/goals_repository.dart';
import 'package:app_elsa_360/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/auth_test_helpers.dart';
import '../billing/billing_test_helpers.dart';
import '../goals/goals_test_helpers.dart' show until;

/// Compartir que anota lo que se envió.
class _RecordingShare implements ReferralShare {
  final sent = <String>[];

  @override
  Future<bool> share(String text) async {
    sent.add(text);
    return true;
  }
}

/// Blocs del Club ELSA con el repositorio real y los simuladores sin
/// pausas. La espera se crea antes de enviar el evento.
void main() {
  late FakeClubElsaRemoteDataSource remote;
  late FakeExternalPayments payments;

  Future<void> world({
    bool pro = true,
    ClubScenario scenario = ClubScenario.level2,
    FakePayment payment = FakePayment.approved,
    bool closeCheckout = false,
    ReferralShare? share,
  }) async {
    remote = FakeClubElsaRemoteDataSource(
      latency: Duration.zero,
      scenario: scenario,
      payment: payment,
      now: () => billingNow,
    );
    payments = FakeExternalPayments(
      latency: Duration.zero,
      closeCheckout: closeCheckout,
    );
    await initTestDependencies(
      billingRemote: FakeBillingRemoteDataSource(
        latency: Duration.zero,
        scenario: pro ? BillingScenario.proAnnual : BillingScenario.freemium,
        now: () => billingNow,
      ),
      externalPayments: payments,
      billingNow: () => billingNow,
      clubElsaRemote: remote,
      referralShare: share,
    );
    await sl<ProfileRepository>().load('u-google', name: 'Laura Gómez');
    await sl<BillingRepository>().refresh();
    // En la app lo carga el bloc global del saldo.
    await sl<ClubElsaRepository>().getBalance();
  }

  T bloc<T extends Object>() {
    final b = sl<T>();
    addTearDown(() => (b as dynamic).close());
    return b;
  }

  ClubElsaRepository repo() => sl<ClubElsaRepository>();

  Future<void> addJersey() async {
    final p = await repo().getProduct(FakeClubElsaRemoteDataSource.jerseyId);
    await repo().addToCart((p as Ok<Product>).value, size: 'L');
  }

  group('saldo', () {
    test('resumen: 8.500 para gastar, nivel 2 y 150 por vencer', () async {
      await world();
      final b = sl<ClubBalanceBloc>();
      final wait = until(b.stream, (s) => s.status == ClubStatus.ready);
      b.add(const ClubBalanceStarted());
      final s = await wait;
      expect(s.balance!.spendable, 8500);
      expect(s.level.number, 2);
      expect(s.progress.missing, 8500);
      expect(PointsRules.expiringSoon(s.balance!.lots, billingNow), 150);
      expect(s.pro, isTrue);
    });

    test('al marcar una sesión hecha pide el saldo y suma una vez', () async {
      await world();
      final b = sl<ClubBalanceBloc>();
      var wait = until(b.stream, (s) => s.status == ClubStatus.ready);
      b.add(const ClubBalanceStarted());
      final before = (await wait).balance!.spendable;
      wait = until(b.stream, (s) => s.earnedId > 0);
      await sl<GoalsRepository>().markSessionDone('sesion-hoy');
      final s = await wait;
      expect(s.balance!.spendable, before + 10);
      expect(s.lastEarned, 10);
    });

    test('Freemium: el estado dice que no es Pro', () async {
      await world(pro: false);
      final b = sl<ClubBalanceBloc>();
      final wait = until(b.stream, (s) => s.status == ClubStatus.ready);
      b.add(const ClubBalanceStarted());
      expect((await wait).pro, isFalse);
    });
  });

  test('historial paginado y filtro de canjes', () async {
    await world();
    final b = bloc<PointsHistoryBloc>();
    var wait = until(b.stream, (s) => s.status == ClubStatus.ready);
    b.add(const PointsHistoryStarted());
    final first = await wait;
    expect(first.items, hasLength(10));
    expect(first.hasMore, isTrue);
    wait = until(b.stream, (s) => s.items.length == 20);
    b.add(const PointsHistoryMoreRequested());
    await wait;
    wait = until(
      b.stream,
      (s) =>
          s.filter == MovementFilter.redeemed && s.status == ClubStatus.ready,
    );
    b.add(const PointsHistoryFilterChanged(MovementFilter.redeemed));
    final redeemed = await wait;
    expect(redeemed.items, isNotEmpty);
    expect(redeemed.items.every((m) => m.points < 0), isTrue);
  });

  group('ranking', () {
    test('Freemium ve solo el top 3', () async {
      await world(pro: false);
      final b = bloc<ClubRankingBloc>();
      final wait = until(b.stream, (s) => s.status == ClubStatus.ready);
      b.add(const ClubRankingStarted());
      final s = await wait;
      expect(s.limited, isTrue);
      expect(s.entries, hasLength(3));
      expect(s.me!.position, 14);
    });

    test('Pro ve la lista entera por páginas', () async {
      await world();
      final b = bloc<ClubRankingBloc>();
      var wait = until(b.stream, (s) => s.status == ClubStatus.ready);
      b.add(const ClubRankingStarted());
      final s = await wait;
      expect(s.limited, isFalse);
      expect(s.nextCursor, isNotNull);
      wait = until(b.stream, (x) => x.meInList);
      b.add(const ClubRankingMoreRequested());
      expect((await wait).entries.length, greaterThan(10));
    });
  });

  test('puntos que dejaste de ganar del mes pasado', () async {
    await world();
    final b = bloc<MissedPointsBloc>();
    var wait = until(b.stream, (s) => s.status == ClubStatus.ready);
    b.add(const MissedPointsStarted());
    await wait;
    wait = until(
      b.stream,
      (s) => s.status == ClubStatus.ready && s.month == DateTime(2026, 11),
    );
    b.add(MissedPointsMonthChanged(DateTime(2026, 11)));
    final s = await wait;
    expect(s.data!.challenges, hasLength(5));
  });

  group('tienda', () {
    test('sin talla no se agrega; con talla sí', () async {
      await world();
      final b = bloc<ProductBloc>();
      var wait = until(b.stream, (s) => s.status == ClubStatus.ready);
      b.add(const ProductStarted(FakeClubElsaRemoteDataSource.jerseyId));
      await wait;
      wait = until(b.stream, (s) => s.sizeError != null);
      b.add(const ProductAddRequested());
      await wait;
      b.add(const ProductSizeSelected('M'));
      wait = until(b.stream, (s) => s.addedId == 1);
      b.add(const ProductAddRequested());
      await wait;
      final cart = await repo().getCart();
      expect((cart as Ok<Cart>).value.lines.single.size, 'M');
    });

    test('«Usar mis puntos»: vista previa 6.804 y \$ 102.060', () async {
      await world();
      await addJersey();
      final b = bloc<CartBloc>();
      var wait = until(b.stream, (s) => s.quote != null);
      b.add(const CartStarted());
      var s = await wait;
      expect(s.quote!.pointsUsed, 6804);
      expect(s.quote!.money, 102060);
      wait = until(b.stream, (x) => !x.usePoints);
      b.add(const CartUsePointsToggled(false));
      s = await wait;
      expect(s.quote!.money, 170100);
    });

    test('pago aprobado: pedido pagado, carrito vacío y puntos '
        'descontados', () async {
      await world();
      await addJersey();
      final b = bloc<CartBloc>();
      var wait = until(b.stream, (s) => s.quote != null);
      b.add(const CartStarted());
      await wait;
      wait = until(b.stream, (s) => s.orderId == 1);
      b.add(const CartPayRequested());
      // El segundo toque no crea otro pedido.
      b.add(const CartPayRequested());
      final s = await wait;
      expect(s.order!.status, OrderStatus.paid);
      expect(s.order!.money, 102060);
      expect(repo().balance!.spendable, 8500 - 6804);
      final orders = (await repo().getOrders() as Ok<List<Order>>).value;
      expect(orders.where((o) => o.status == OrderStatus.paid), hasLength(1));
    });

    test('pago rechazado: los puntos vuelven', () async {
      await world(payment: FakePayment.rejected);
      await addJersey();
      final b = bloc<CartBloc>();
      var wait = until(b.stream, (s) => s.quote != null);
      b.add(const CartStarted());
      await wait;
      wait = until(b.stream, (s) => s.orderId == 1);
      b.add(const CartPayRequested());
      expect((await wait).order!.status, OrderStatus.paymentRejected);
      expect(repo().balance!.spendable, 8500);
    });

    test('pago en proceso: el pedido queda pendiente', () async {
      await world(payment: FakePayment.pending);
      await addJersey();
      final b = bloc<CartBloc>();
      var wait = until(b.stream, (s) => s.quote != null);
      b.add(const CartStarted());
      await wait;
      wait = until(b.stream, (s) => s.orderId == 1);
      b.add(const CartPayRequested());
      expect((await wait).order!.status, OrderStatus.paymentPending);
    });

    test('cerrar la pasarela deja el pedido por pagar y se puede '
        'cancelar', () async {
      await world(closeCheckout: true);
      await addJersey();
      final cart = bloc<CartBloc>();
      var wait = until(cart.stream, (s) => s.quote != null);
      cart.add(const CartStarted());
      await wait;
      wait = until(cart.stream, (s) => s.orderId == 1);
      cart.add(const CartPayRequested());
      final order = (await wait).order!;
      expect(order.status, OrderStatus.awaitingPayment);
      expect(repo().balance!.spendable, 8500 - 6804);

      final b = bloc<OrderBloc>();
      var w = until(b.stream, (s) => s.status == ClubStatus.ready);
      b.add(OrderStarted(order.id, order: order));
      await w;
      w = until(b.stream, (s) => s.done == OrderAction.cancel);
      b.add(const OrderCancelRequested());
      expect((await w).order!.status, OrderStatus.cancelled);
      expect(repo().balance!.spendable, 8500);
    });
  });

  test('devolución: motivo obligatorio y luego solicitada', () async {
    await world();
    final b = bloc<OrderBloc>();
    var wait = until(b.stream, (s) => s.status == ClubStatus.ready);
    b.add(const OrderStarted(FakeClubElsaRemoteDataSource.deliveredOrderId));
    expect((await wait).order!.status, OrderStatus.delivered);
    wait = until(b.stream, (s) => s.reasonError != null);
    b.add(const OrderReturnSubmitted());
    await wait;
    b.add(const OrderReturnReasonChanged(ReturnReason.sizeDoesNotFit));
    wait = until(b.stream, (s) => s.done == OrderAction.requestReturn);
    b.add(const OrderReturnSubmitted());
    expect((await wait).order!.status, OrderStatus.returnRequested);
  });

  group('beneficios', () {
    test('bono de carrera: nivel 2 no alcanza; nivel 3 lo emite', () async {
      await world(scenario: ClubScenario.level3);
      final b = bloc<RaceBonusBloc>();
      var wait = until(b.stream, (s) => s.status == ClubStatus.ready);
      b.add(const RaceBonusStarted());
      final s = await wait;
      b.add(RaceBonusRaceSelected(s.offer!.races.first.id));
      wait = until(b.stream, (x) => x.issuedId == 1);
      b.add(const RaceBonusIssueRequested());
      final issued = await wait;
      expect(issued.code!.code, isNotEmpty);
      expect(issued.code!.race.id, s.offer!.races.first.id);
    });

    test('salida gratis: se reclama y queda el código', () async {
      await world();
      final b = bloc<LevelBenefitsBloc>();
      var wait = until(b.stream, (s) => s.status == ClubStatus.ready);
      b.add(const LevelBenefitsStarted());
      expect((await wait).ride!.code, isNull);
      wait = until(b.stream, (s) => s.claimedId == 1);
      b.add(const FreeRideClaimRequested());
      expect((await wait).ride!.code, startsWith('SALIDA-'));
    });
  });

  group('referidos', () {
    test('usa el código de la cuenta y comparte', () async {
      final share = _RecordingShare();
      await world(share: share);
      final b = bloc<ReferralsBloc>();
      var wait = until(b.stream, (s) => s.status == ClubStatus.ready);
      b.add(const ReferralsStarted());
      final s = await wait;
      expect(s.info!.code, 'LAURA7Q');
      expect(s.info!.referrals, hasLength(3));
      wait = until(b.stream, (x) => x.sharedId == 1);
      b.add(ReferralShareRequested(s.info!.link));
      await wait;
      expect(share.sent.single, contains('LAURA7Q'));
    });

    test('sin compartir disponible, se copia', () async {
      await world();
      final b = bloc<ReferralsBloc>();
      var wait = until(b.stream, (s) => s.status == ClubStatus.ready);
      b.add(const ReferralsStarted());
      await wait;
      wait = until(b.stream, (x) => x.copyId == 1);
      b.add(const ReferralShareRequested('elsa360.com/r/LAURA7Q'));
      await wait;
    });
  });

  test('sin conexión el saldo dice por qué', () async {
    await world();
    remote.offline = true;
    final b = bloc<PointsHistoryBloc>();
    final wait = until(b.stream, (s) => s.status == ClubStatus.failure);
    b.add(const PointsHistoryStarted());
    expect((await wait).failure, ClubElsaFailureType.offline);
  });
}
