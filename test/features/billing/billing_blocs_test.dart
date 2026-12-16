import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:app_elsa_360/features/billing/domain/entities/billing_failure.dart';
import 'package:app_elsa_360/features/billing/domain/entities/payment.dart';
import 'package:app_elsa_360/features/billing/domain/repositories/billing_repository.dart';
import 'package:app_elsa_360/features/billing/domain/services/subscription_rules.dart';
import 'package:app_elsa_360/features/billing/domain/usecases/billing_usecases.dart';
import 'package:app_elsa_360/features/billing/presentation/bloc/checkout/checkout_bloc.dart';
import 'package:app_elsa_360/features/billing/presentation/bloc/entitlements/entitlements_bloc.dart';
import 'package:app_elsa_360/features/billing/presentation/bloc/my_plan/my_plan_bloc.dart';
import 'package:app_elsa_360/features/billing/presentation/bloc/redeem_gift/redeem_gift_bloc.dart';
import 'package:app_elsa_360/features/billing/presentation/bloc/restore/restore_bloc.dart';
import 'package:app_elsa_360/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/auth_test_helpers.dart';
import '../goals/goals_test_helpers.dart' show until;

/// Blocs de pagos con el repositorio real y el simulador sin pausas. La
/// espera se crea antes de enviar el evento.
void main() {
  late FakeBillingRemoteDataSource remote;

  Future<void> world({
    BillingScenario scenario = BillingScenario.freemium,
    List<String> receipts = const [],
    bool failRestore = false,
  }) async {
    remote = FakeBillingRemoteDataSource(
      latency: Duration.zero,
      scenario: scenario,
      failRestore: failRestore,
    );
    await initTestDependencies(
      billingRemote: remote,
      storePurchases: FakeStorePurchases(receipts: receipts),
    );
    // El plan es de cada persona: alguien tiene que haber entrado.
    await sl<ProfileRepository>().load('u-google', name: 'Laura Gómez');
    await sl<BillingRepository>().refresh();
  }

  T bloc<T extends Object>() {
    final b = sl<T>();
    addTearDown(() => (b as dynamic).close());
    return b;
  }

  /// Hasta la revisión con [card]: suscripción mensual (o pago único con
  /// [mode]) y el cobro autorizado.
  Future<CheckoutBloc> toReview(
    String card, {
    CheckoutMode mode = CheckoutMode.subscribe,
  }) async {
    final b = bloc<CheckoutBloc>();
    var wait = until(b.stream, (s) => s.status == CheckoutStatus.ready);
    b.add(const CheckoutStarted());
    expect((await wait).step, CheckoutStep.choose);

    wait = until(b.stream, (s) => s.step == CheckoutStep.plan);
    b
      ..add(CheckoutModeChosen(mode))
      ..add(const CheckoutContinued());
    await wait;

    wait = until(
      b.stream,
      (s) =>
          s.step == CheckoutStep.method &&
          s.contractsStatus == CheckoutStatus.ready,
    );
    b.add(const CheckoutContinued());
    await wait;

    wait = until(b.stream, (s) => s.step == CheckoutStep.review);
    b
      ..add(const CheckoutMethodTabChanged(PaymentMethodKind.card))
      ..add(
        CheckoutCardChanged(
          number: card,
          holder: 'Laura Gómez',
          expiry: '12/30',
          cvc: '123',
        ),
      )
      ..add(const CheckoutAcceptChanged(true))
      ..add(const CheckoutContinued());
    final review = await wait;
    // Lo escrito de la tarjeta se borra apenas la pasarela responde.
    expect(review.card.number, isEmpty);
    expect(review.method!.label, endsWith(card.substring(card.length - 4)));
    if (mode == CheckoutMode.subscribe) {
      b.add(const CheckoutAuthorizeChanged(true));
    }
    return b;
  }

  group('CheckoutBloc', () {
    test('compra aprobada: verificando y luego Pro sin recargar', () async {
      await world();
      final entitlements = sl<EntitlementsBloc>()
        ..add(const EntitlementsStarted());
      final pro = until(entitlements.stream, (s) => s.pro);
      final b = await toReview(FakeBilling.cardApproved);

      final verifying = until(b.stream, (s) => s.verifying);
      final done = until(
        b.stream,
        (s) => s.outcome == PurchaseOutcome.active && !s.verifying,
      );
      b.add(const CheckoutContinued());
      final v = await verifying;
      expect(v.step, CheckoutStep.result);
      expect(v.busy, isTrue);
      await done;
      expect((await pro).chip.kind, PlanChipKind.pro);
      expect(sl<HasEntitlement>().current.pro, isTrue);
      expect(remote.purchases, 1);
    });

    test('tarjeta rechazada: no da Pro y deja probar otro medio', () async {
      await world();
      final b = await toReview(FakeBilling.cardDeclined);
      final done = until(b.stream, (s) => s.outcome != null && !s.busy);
      b.add(const CheckoutContinued());
      final s = await done;
      expect(s.outcome, PurchaseOutcome.declined);
      expect(s.verifying, isFalse);
      expect(sl<HasEntitlement>().current.pro, isFalse);

      final method = until(b.stream, (s) => s.step == CheckoutStep.method);
      b.add(const CheckoutMethodRequested());
      expect((await method).method, isNull);
    });

    test('pago cancelado en la pasarela: no da Pro', () async {
      await world();
      final b = await toReview(FakeBilling.cardCancelled);
      final done = until(b.stream, (s) => s.outcome != null && !s.busy);
      b.add(const CheckoutContinued());
      expect((await done).outcome, PurchaseOutcome.cancelled);
      expect(sl<HasEntitlement>().current.pro, isFalse);
    });

    test('pago único pendiente: en validación hasta que el servidor '
        'confirma', () async {
      await world();
      final entitlements = sl<EntitlementsBloc>()
        ..add(const EntitlementsStarted());
      final b = await toReview(
        FakeBilling.cardPending,
        mode: CheckoutMode.oneTime,
      );
      final done = until(b.stream, (s) => s.outcome != null && !s.busy);
      b.add(const CheckoutContinued());
      expect((await done).outcome, PurchaseOutcome.validating);
      expect(sl<HasEntitlement>().current.pro, isFalse);
      expect(
        (await until(entitlements.stream, (s) => s.paymentPending)).pro,
        isFalse,
      );

      // Otra compra mientras se valida: no se permite.
      final again = await sl<PurchasePlan>()(
        PurchaseRequest(
          planId: FakeBilling.annual.id,
          mode: CheckoutMode.oneTime,
          methodId: 'tok_ok_4242',
        ),
      );
      expect(
        (again as Err).failure,
        const BillingFailure(BillingFailureType.busy),
      );

      remote.confirmPending();
      final pro = until(entitlements.stream, (s) => s.pro);
      await sl<BillingRepository>().refresh();
      expect((await pro).paymentPending, isFalse);
    });

    test('doble toque en «Pagar»: un solo cobro', () async {
      await world();
      final b = await toReview(FakeBilling.cardApproved);
      final done = until(
        b.stream,
        (s) => s.outcome == PurchaseOutcome.active && !s.busy,
      );
      b
        ..add(const CheckoutContinued())
        ..add(const CheckoutContinued())
        ..add(const CheckoutContinued());
      await done;
      expect(remote.purchases, 1);
    });

    test('el mismo plan que ya renueva: no se cobra de nuevo', () async {
      await world(scenario: BillingScenario.proMonthly);
      final r = await sl<PurchasePlan>()(
        PurchaseRequest(
          planId: FakeBilling.monthly.id,
          mode: CheckoutMode.subscribe,
          methodId: 'tok_ok_4242',
        ),
      );
      expect(
        (r as Err).failure,
        const BillingFailure(BillingFailureType.samePlan),
      );
      expect(remote.purchases, 0);
    });

    test('sin pasar la validación de la tarjeta no se envía', () async {
      await world();
      final b = bloc<CheckoutBloc>();
      var wait = until(b.stream, (s) => s.status == CheckoutStatus.ready);
      b.add(const CheckoutStarted(mode: CheckoutMode.subscribe));
      await wait;
      wait = until(b.stream, (s) => s.contractsStatus == CheckoutStatus.ready);
      b.add(const CheckoutContinued());
      await wait;
      wait = until(b.stream, (s) => s.showErrors);
      b
        ..add(const CheckoutMethodTabChanged(PaymentMethodKind.card))
        ..add(const CheckoutCardChanged(number: '4242 4242 4242 4241'))
        ..add(const CheckoutAcceptChanged(true))
        ..add(const CheckoutContinued());
      final s = await wait;
      expect(s.step, CheckoutStep.method);
      expect(s.cardErrors, isNotEmpty);
      expect(s.method, isNull);
    });
  });

  group('RestoreBloc', () {
    Future<RestoreStatus> restore() async {
      final b = bloc<RestoreBloc>();
      final done = until(b.stream, (s) => s.status != RestoreStatus.running);
      b.add(const RestoreRequested());
      return (await done).status;
    }

    test('con compra en la tienda: restaurada y Pro', () async {
      await world(receipts: [FakeBilling.storeReceipt]);
      expect(await restore(), RestoreStatus.restored);
      expect(sl<HasEntitlement>().current.pro, isTrue);
    });

    test('sin compras: no hay nada que restaurar', () async {
      await world();
      expect(await restore(), RestoreStatus.nothing);
      expect(sl<HasEntitlement>().current.pro, isFalse);
    });

    test('la tienda falla: error', () async {
      await world(receipts: [FakeBilling.storeReceipt], failRestore: true);
      expect(await restore(), RestoreStatus.failure);
    });
  });

  group('MyPlanBloc', () {
    test(
      'cancelar la renovación: sigue Pro hasta el fin del periodo',
      () async {
        await world(scenario: BillingScenario.proMonthly);
        final b = bloc<MyPlanBloc>();
        var wait = until(b.stream, (s) => s.status == MyPlanStatus.ready);
        b.add(const MyPlanStarted());
        final ready = await wait;
        expect(ready.view, MyPlanView.renewing);
        expect(ready.canCancel, isTrue);

        // El aviso llega y luego la suscripción que manda el servidor.
        wait = until(
          b.stream,
          (s) => s.done == MyPlanDone.cancelled && !s.subscription!.renews,
        );
        b.add(const MyPlanCancelConfirmed());
        final s = await wait;
        expect(s.subscription!.renews, isFalse);
        expect(s.view, MyPlanView.ending);
        expect(s.canCancel, isFalse);
        expect(sl<HasEntitlement>().current.pro, isTrue);
      },
    );

    test('cambiar de plan: queda para el próximo cobro', () async {
      await world(scenario: BillingScenario.proMonthly);
      final b = bloc<MyPlanBloc>();
      var wait = until(b.stream, (s) => s.status == MyPlanStatus.ready);
      b.add(const MyPlanStarted());
      await wait;
      wait = until(
        b.stream,
        (s) =>
            s.done == MyPlanDone.planChanged &&
            s.subscription!.scheduledPlan != null,
      );
      b
        ..add(MyPlanChangePlanSelected(FakeBilling.annual.id))
        ..add(const MyPlanChangePlanAuthorized(true))
        ..add(const MyPlanChangePlanSubmitted());
      final s = await wait;
      expect(s.subscription!.scheduledPlan!.id, FakeBilling.annual.id);
      expect(s.subscription!.plan!.id, FakeBilling.monthly.id);
    });
  });

  group('RedeemGiftBloc', () {
    test('código de regalo: una vez por persona', () async {
      await world();
      final b = bloc<RedeemGiftBloc>();
      var wait = until(b.stream, (s) => s.until != null && !s.busy);
      b
        ..add(const RedeemGiftCodeChanged(' elsaferia '))
        ..add(const RedeemGiftSubmitted());
      await wait;
      expect(sl<HasEntitlement>().current.pro, isTrue);

      final again = sl<RedeemGiftBloc>();
      addTearDown(again.close);
      final failed = until(again.stream, (s) => s.failure != null);
      again
        ..add(const RedeemGiftCodeChanged(FakeBilling.gift))
        ..add(const RedeemGiftSubmitted());
      expect((await failed).failure, BillingFailureType.giftUsed);
    });
  });

  test('NoParams: GetSubscription trae la suscripción del servidor', () async {
    await world(scenario: BillingScenario.trial);
    final r = await sl<GetSubscription>()(const NoParams());
    expect(r, isA<Ok>());
  });
}
