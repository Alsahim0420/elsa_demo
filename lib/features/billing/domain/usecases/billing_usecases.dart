import 'dart:async';

import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/billing_failure.dart';
import '../entities/entitlements.dart';
import '../entities/payment.dart';
import '../entities/pro_feature.dart';
import '../entities/pro_plan.dart';
import '../entities/subscription.dart';
import '../repositories/billing_repository.dart';
import '../services/subscription_rules.dart';
import '../validators/payment_validators.dart';

/// Reloj del dominio (inyectable en pruebas).
typedef Clock = DateTime Function();

/// Derechos de acceso con su fecha: la única consulta para saber qué puede
/// usar la persona. Todas las funciones de pago pasan por aquí.
class HasEntitlement {
  const HasEntitlement(this._repository, this._clock);
  final BillingRepository _repository;
  final Clock _clock;

  Entitlements get current =>
      EntitlementRules.of(_repository.current?.subscription, _clock());

  bool call(ProFeature feature, {int used = 0}) =>
      current.allows(feature, used: used);

  int? limit(ProFeature feature) => current.limit(feature);
}

/// Los derechos cada vez que cambian (sin recargar).
class WatchEntitlements {
  const WatchEntitlements(this._repository, this._clock);
  final BillingRepository _repository;
  final Clock _clock;

  Stream<Entitlements> call() => _repository.changes
      .map((s) => EntitlementRules.of(s.subscription, _clock()))
      .distinct();
}

class GetSubscription extends UseCase<Subscription, NoParams> {
  const GetSubscription(this._repository);
  final BillingRepository _repository;

  @override
  Future<Result<Subscription>> call(NoParams params) => _repository.refresh();
}

/// Suscripción y «verificando» cada vez que cambian.
class WatchSubscription {
  const WatchSubscription(this._repository);
  final BillingRepository _repository;

  BillingSnapshot? get current => _repository.current;
  Stream<BillingSnapshot> call() => _repository.changes;
}

class VerifyPurchase extends UseCase<Subscription, NoParams> {
  const VerifyPurchase(this._repository);
  final BillingRepository _repository;

  @override
  Future<Result<Subscription>> call(NoParams params) =>
      _repository.verifyPurchase();
}

class GetPlans extends UseCase<PlanCatalog, NoParams> {
  const GetPlans(this._repository);
  final BillingRepository _repository;

  @override
  Future<Result<PlanCatalog>> call(NoParams params) => _repository.getPlans();
}

class ApplyCode extends UseCase<DiscountQuote, (String, String)> {
  const ApplyCode(this._repository);
  final BillingRepository _repository;

  /// (código, plan).
  @override
  Future<Result<DiscountQuote>> call((String, String) params) {
    final error = PaymentValidators.code(params.$1);
    if (error != null) {
      return Future.value(
        const Err(BillingFailure(BillingFailureType.invalidCode)),
      );
    }
    return _repository.applyCode(
      PaymentValidators.normalizeCode(params.$1),
      params.$2,
    );
  }
}

class GetPaymentContracts extends UseCase<PaymentContracts, NoParams> {
  const GetPaymentContracts(this._repository);
  final BillingRepository _repository;

  @override
  Future<Result<PaymentContracts>> call(NoParams params) =>
      _repository.getContracts();
}

class RegisterCard extends UseCase<PaymentMethod, CardDetails> {
  const RegisterCard(this._repository);
  final BillingRepository _repository;

  @override
  Future<Result<PaymentMethod>> call(CardDetails card) =>
      _repository.registerCard(card);
}

class RequestNequi extends UseCase<NequiRequest, String> {
  const RequestNequi(this._repository);
  final BillingRepository _repository;

  @override
  Future<Result<NequiRequest>> call(String phone) =>
      _repository.requestNequi(PaymentValidators.digits(phone));
}

class ConfirmNequi
    extends UseCase<(NequiStatus, PaymentMethod?), NequiRequest> {
  const ConfirmNequi(this._repository);
  final BillingRepository _repository;

  @override
  Future<Result<(NequiStatus, PaymentMethod?)>> call(NequiRequest r) =>
      _repository.checkNequi(r);
}

/// Compra un plan. Evita compras duplicadas: mientras una está en curso,
/// otra devuelve `busy`; y si la persona ya tiene Pro que se renueva, no
/// se vuelve a cobrar lo mismo.
class PurchasePlan extends UseCase<PurchaseOutcome, PurchaseRequest> {
  PurchasePlan(this._repository, this._clock);
  final BillingRepository _repository;
  final Clock _clock;
  bool _running = false;

  @override
  Future<Result<PurchaseOutcome>> call(PurchaseRequest request) async {
    if (_running) {
      return const Err(BillingFailure(BillingFailureType.busy));
    }
    final s = _repository.current?.subscription;
    if (s != null &&
        request.mode != CheckoutMode.extendTrial &&
        SubscriptionRules.effectiveStatus(s, _clock()) ==
            SubscriptionStatus.active &&
        s.renews &&
        s.queued == null &&
        s.plan?.id == request.planId) {
      return const Err(BillingFailure(BillingFailureType.samePlan));
    }
    if (s?.pendingPlan != null) {
      return const Err(BillingFailure(BillingFailureType.busy));
    }
    _running = true;
    try {
      return await _repository.purchase(request);
    } finally {
      _running = false;
    }
  }
}

/// Stripe en dólares (PAG-011).
class PayExternally extends UseCase<PurchaseOutcome, (String, String?)> {
  PayExternally(this._repository);
  final BillingRepository _repository;
  bool _running = false;

  @override
  Future<Result<PurchaseOutcome>> call((String, String?) params) async {
    if (_running) return const Err(BillingFailure(BillingFailureType.busy));
    _running = true;
    try {
      return await _repository.payExternally(params.$1, code: params.$2);
    } finally {
      _running = false;
    }
  }
}

/// Paga en Wompi la parte en dinero de un pedido de otro feature (tienda del
/// Club ELSA). Un segundo toque mientras se paga no abre otra pasarela.
class PayOrderExternally extends UseCase<bool, (String, int)> {
  PayOrderExternally(this._repository);
  final BillingRepository _repository;
  bool _running = false;

  @override
  Future<Result<bool>> call((String, int) params) async {
    if (_running) return const Err(BillingFailure(BillingFailureType.busy));
    _running = true;
    try {
      return await _repository.payOrder(params.$1, params.$2);
    } finally {
      _running = false;
    }
  }
}

class StartTrial extends UseCase<void, NoParams> {
  const StartTrial(this._repository);
  final BillingRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.startTrial();
}

class ChangePlan extends UseCase<void, String> {
  const ChangePlan(this._repository);
  final BillingRepository _repository;

  @override
  Future<Result<void>> call(String planId) {
    final s = _repository.current?.subscription;
    final next = s?.scheduledPlan ?? s?.plan;
    if (next?.id == planId) {
      return Future.value(
        const Err(BillingFailure(BillingFailureType.samePlan)),
      );
    }
    return _repository.changePlan(planId);
  }
}

class CancelRenewal extends UseCase<void, NoParams> {
  const CancelRenewal(this._repository);
  final BillingRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.cancelRenewal();
}

class RestorePurchases extends UseCase<RestoreOutcome, NoParams> {
  RestorePurchases(this._repository);
  final BillingRepository _repository;
  bool _running = false;

  @override
  Future<Result<RestoreOutcome>> call(NoParams params) async {
    if (_running) return const Err(BillingFailure(BillingFailureType.busy));
    _running = true;
    try {
      return await _repository.restore();
    } finally {
      _running = false;
    }
  }
}

class RedeemGift extends UseCase<DateTime, String> {
  const RedeemGift(this._repository);
  final BillingRepository _repository;

  @override
  Future<Result<DateTime>> call(String code) {
    if (PaymentValidators.code(code) != null) {
      return Future.value(
        const Err(BillingFailure(BillingFailureType.giftInvalid)),
      );
    }
    return _repository.redeemGift(PaymentValidators.normalizeCode(code));
  }
}
