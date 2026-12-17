import 'dart:async';

import '../../../../core/domain/person_ref.dart';
import '../../domain/entities/payment.dart';
import '../../domain/entities/pro_plan.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/billing_repository.dart';
import '../models/billing_models.dart';
import 'billing_data_sources.dart';

/// Cómo empieza la persona en el simulador. Las fechas son relativas a hoy
/// (en Penpot son ejemplos: «termina el 9 de diciembre»…).
enum BillingScenario {
  /// Freemium registrada hace 3 meses (sin coach de nutrición).
  freemium,

  /// Freemium registrada hace 10 días (coach de nutrición abierto).
  newUser,

  /// Prueba de 7 días: usó 2, quedan 5; puede extenderla a 14 con regalo
  /// vigente (PAG-006 · Con extensión).
  trial,

  /// Prueba con 3 días: Inicio muestra «Elige tu plan» (PAG-001).
  trialEnding,

  /// Prueba con el regalo vencido: extender da 7 días desde hoy.
  trialGiftExpired,

  /// Prueba extendida con Nequi y Pro mensual al terminar (PAG-013).
  trialExtended,

  /// Freemium que puede empezar 14 días sin tarjeta (PAG-003, variante).
  trialAvailable,

  /// Prueba de 14 días sin medio de pago (PAG-013 · Prueba 14 días).
  trial14,

  /// Pro mensual que se renueva (en 20 días).
  proMonthly,

  /// Pro anual que se renueva.
  proAnnual,

  /// Pro mensual que se renueva en 5 días (chip «Renueva en 5 días»).
  renewingSoon,

  /// Pro anual sin renovación que termina en 5 días (chip «Pro · 5 días»).
  endingSoon,

  /// Pro anual con cambio a mensual en el próximo cobro.
  scheduledChange,

  /// Pro anual y, al terminar, Pro mensual ya pagado (En cola).
  queuedPaid,

  /// Pro anual y, al terminar, días de Pro de regalo.
  queuedGift,

  /// No se pudo cobrar la renovación: Pro 5 días más.
  gracePeriod,

  /// Tuvo Pro y terminó.
  expired,

  /// Pago único en validación (PAG-010 · Pago en proceso).
  pendingPayment,

  /// Freemium que paga en dólares con Stripe (PAG-011).
  usd,
}

/// Datos fijos del simulador, para las pruebas.
abstract final class FakeBilling {
  // Tarjetas (cualquier nombre, vencimiento futuro y CVC de 3 dígitos).
  static const cardApproved = '4242 4242 4242 4242';
  static const cardDeclined = '4000 0000 0000 0002';
  static const cardPending = '4000 0000 0000 9995';

  /// Cierra la pasarela antes de pagar (cancelada por la persona).
  static const cardCancelled = '4000 0000 0000 0069';

  // Nequi.
  static const nequiApproved = '300 123 4567';
  static const nequiRejected = '300 000 0002';
  static const nequiPending = '300 000 0003';

  // Códigos.
  static const discount = 'NAIRO3M';
  static const freeCode = 'ELSA100';
  static const gift = 'ELSAFERIA';
  static const giftExpired = 'VERANO25';

  /// Recibo que restaura Pro anual.
  static const storeReceipt = 'store_pro_annual';

  static const nequiMethod = PaymentMethod(
    id: 'pm_nequi',
    kind: PaymentMethodKind.nequi,
    label: 'Nequi',
  );

  static const monthly = ProPlan(
    id: 'pro_monthly',
    period: PlanPeriod.monthly,
    price: r'$ 49.000',
    days: 30,
  );
  static const quarterly = ProPlan(
    id: 'pro_quarterly',
    period: PlanPeriod.quarterly,
    price: r'$ 125.000',
    days: 90,
    perMonth: r'$ 41.667',
  );
  static const semiannual = ProPlan(
    id: 'pro_semiannual',
    period: PlanPeriod.semiannual,
    price: r'$ 209.000',
    days: 180,
    perMonth: r'$ 34.833',
  );
  static const annual = ProPlan(
    id: 'pro_annual',
    period: PlanPeriod.annual,
    price: r'$ 349.000',
    days: 365,
    perMonth: r'$ 29.083',
  );
  static const plans = [monthly, quarterly, semiannual, annual];

  static const usdPlans = [
    ProPlan(
      id: 'pro_monthly_usd',
      period: PlanPeriod.monthly,
      price: r'US$ 19,99',
      days: 30,
    ),
    ProPlan(
      id: 'pro_quarterly_usd',
      period: PlanPeriod.quarterly,
      price: r'US$ 49,99',
      days: 90,
      perMonth: r'US$ 16,66',
    ),
    ProPlan(
      id: 'pro_semiannual_usd',
      period: PlanPeriod.semiannual,
      price: r'US$ 89,99',
      days: 180,
      perMonth: r'US$ 15,00',
    ),
    ProPlan(
      id: 'pro_annual_usd',
      period: PlanPeriod.annual,
      price: r'US$ 139,99',
      days: 365,
      perMonth: r'US$ 11,67',
    ),
  ];

  /// Precio de hoy con NAIRO3M (10 % menos; lo calcula el servidor).
  static const discounted = {
    'pro_monthly': r'$ 44.100',
    'pro_quarterly': r'$ 112.500',
    'pro_semiannual': r'$ 188.100',
    'pro_annual': r'$ 314.100',
  };
}

/// Backend de suscripciones simulado (una suscripción por persona).
///
/// **Casos para probar** (con [scenario]; ver [BillingScenario]):
/// - Compra con tarjeta: [FakeBilling.cardApproved] se aprueba,
///   [FakeBilling.cardDeclined] la rechaza el banco («El cobro no se pudo
///   completar»), [FakeBilling.cardPending] queda en validación (pago único
///   «Validando tu pago»; se confirma con [confirmPending] o solo tras
///   [confirmPendingAfter]) y [FakeBilling.cardCancelled] la cancela la
///   persona.
/// - Nequi: [FakeBilling.nequiApproved] se aprueba al tocar «Ya la aprobé»,
///   [FakeBilling.nequiRejected] la rechaza la persona y
///   [FakeBilling.nequiPending] sigue sin aprobar.
/// - En prueba o con Pro, suscribirse deja el plan **en cola** (empieza al
///   terminar lo actual).
/// - Códigos: NAIRO3M baja el precio, ELSA100 deja el cobro en cero
///   (activa sin medio y sin renovación) y cualquier otro no es válido.
/// - Regalos: ELSAFERIA da Pro 14 días la primera vez y después «ya usó
///   un regalo»; VERANO25 no está vigente.
/// - Restaurar: con [storeReceipts] que traigan Pro se restaura; vacío, no
///   hay nada; con [failRestore], error.
/// - Banderas: [failLoads], [failContracts], [failSaves],
///   [priceChangeOnExtend] (una vez: «El precio de ese plan cambió»),
///   [offline]; la pasarela en dólares en [FakeExternalPayments].
class FakeBillingRemoteDataSource implements BillingRemoteDataSource {
  FakeBillingRemoteDataSource({
    this.scenario = BillingScenario.freemium,
    this.latency = const Duration(milliseconds: 600),
    this.failLoads = false,
    this.failContracts = false,
    this.failSaves = false,
    this.failRestore = false,
    this.priceChangeOnExtend = false,
    this.offline = false,
    this.confirmPendingAfter,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  BillingScenario scenario;
  final Duration latency;
  bool failLoads;
  bool failContracts;
  bool failSaves;
  bool failRestore;
  bool priceChangeOnExtend;
  bool offline;

  /// El pago único en validación se confirma solo tras este tiempo.
  final Duration? confirmPendingAfter;
  final DateTime Function() _now;

  final Map<String, Subscription> _subs = {};
  final Set<String> _giftUsed = {};
  Timer? _confirmTimer;

  /// Cuántas compras llegaron (para probar que no se duplican).
  int purchases = 0;

  DateTime _day(int offset) {
    final n = _now();
    return DateTime(n.year, n.month, n.day + offset);
  }

  Future<void> _wait() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (offline) throw const BillingException(BillingException.offline);
  }

  Subscription _initial() {
    final registered = _day(-90);
    final base = Subscription.freemium(registered);
    Subscription paid(
      ProPlan plan,
      int days, {
      bool renews = true,
      PaymentMethod? method = FakeBilling.nequiMethod,
    }) => Subscription(
      status: SubscriptionStatus.active,
      registeredAt: registered,
      plan: plan,
      endsAt: _day(days),
      renews: renews,
      nextChargeAt: renews ? _day(days) : null,
      nextChargePrice: renews ? plan.price : null,
      method: method,
    );
    Subscription trial(int left, {bool giftValid = true}) => Subscription(
      status: SubscriptionStatus.trial,
      registeredAt: _day(-(7 - left)),
      endsAt: _day(left),
      trialDaysUsed: 7 - left,
      trialDaysTotal: 7,
      extension: TrialExtension(
        giftValid: giftValid,
        endsAt: giftValid ? _day(left + 7) : _day(7),
        chargeFrom: giftValid ? _day(left + 6) : _day(6),
      ),
    );
    return switch (scenario) {
      BillingScenario.freemium || BillingScenario.usd => base,
      BillingScenario.newUser => Subscription.freemium(_day(-10)),
      BillingScenario.trial => trial(5),
      BillingScenario.trialEnding => trial(3),
      BillingScenario.trialGiftExpired => trial(5, giftValid: false),
      BillingScenario.trialExtended => Subscription(
        status: SubscriptionStatus.trial,
        registeredAt: _day(-2),
        plan: FakeBilling.monthly,
        endsAt: _day(12),
        renews: true,
        nextChargeAt: _day(11),
        nextChargePrice: FakeBilling.monthly.price,
        method: FakeBilling.nequiMethod,
        trialDaysUsed: 2,
        trialDaysTotal: 14,
        trialExtended: true,
      ),
      BillingScenario.trialAvailable => Subscription(
        status: SubscriptionStatus.freemium,
        registeredAt: _day(-1),
        trialAvailable: true,
      ),
      BillingScenario.trial14 => Subscription(
        status: SubscriptionStatus.trial,
        registeredAt: _day(-7),
        endsAt: _day(7),
        trialDaysUsed: 7,
        trialDaysTotal: 14,
      ),
      BillingScenario.proMonthly => paid(FakeBilling.monthly, 20),
      BillingScenario.proAnnual => paid(FakeBilling.annual, 359),
      BillingScenario.renewingSoon => paid(FakeBilling.monthly, 5),
      BillingScenario.endingSoon => paid(FakeBilling.annual, 5, renews: false),
      BillingScenario.scheduledChange => paid(FakeBilling.annual, 359).copyWith(
        scheduledPlan: () => FakeBilling.monthly,
        nextChargePrice: () => FakeBilling.monthly.price,
      ),
      BillingScenario.queuedPaid =>
        paid(FakeBilling.annual, 359, renews: false).copyWith(
          queued: () => QueuedAccess(
            kind: QueuedKind.paid,
            until: _day(359 + 30),
            plan: FakeBilling.monthly,
          ),
          renews: true,
          nextChargeAt: () => _day(359 + 30),
          nextChargePrice: () => FakeBilling.monthly.price,
        ),
      BillingScenario.queuedGift => paid(FakeBilling.annual, 359).copyWith(
        queued: () =>
            QueuedAccess(kind: QueuedKind.gift, until: _day(359 + 30)),
      ),
      BillingScenario.gracePeriod => paid(
        FakeBilling.annual,
        5,
      ).copyWith(status: SubscriptionStatus.gracePeriod),
      BillingScenario.expired => Subscription(
        status: SubscriptionStatus.expired,
        registeredAt: registered,
        plan: FakeBilling.monthly,
        endsAt: _day(-3),
      ),
      BillingScenario.pendingPayment => base.copyWith(
        pendingPlan: () => FakeBilling.annual,
      ),
    };
  }

  Subscription _of(PersonRef me) => _subs.putIfAbsent(me.id, _initial);

  /// Cambia la suscripción de [me] (para pruebas y simulaciones).
  void setSubscription(PersonRef me, Subscription s) => _subs[me.id] = s;
  Subscription? subscriptionOf(String personId) => _subs[personId];

  /// Confirma los pagos únicos en validación de todos.
  void confirmPending() {
    for (final e in _subs.entries.toList()) {
      final plan = e.value.pendingPlan;
      if (plan == null) continue;
      _subs[e.key] = _activate(
        e.value,
        plan,
        renews: false,
        method: null,
      ).copyWith(pendingPlan: () => null);
    }
  }

  void dispose() => _confirmTimer?.cancel();

  ProPlan _plan(String id) {
    for (final p in [...FakeBilling.plans, ...FakeBilling.usdPlans]) {
      if (p.id == id) return p;
    }
    throw const BillingException(BillingException.failed);
  }

  Subscription _activate(
    Subscription s,
    ProPlan plan, {
    required bool renews,
    required PaymentMethod? method,
  }) {
    final end = _day(plan.days);
    return s.copyWith(
      status: SubscriptionStatus.active,
      plan: () => plan,
      endsAt: () => end,
      renews: renews,
      nextChargeAt: () => renews ? end : null,
      nextChargePrice: () => renews ? plan.price : null,
      method: () => method,
      scheduledPlan: () => null,
      queued: () => null,
      extension: () => null,
      trialExtended: false,
      trialAvailable: false,
    );
  }

  @override
  Future<SubscriptionModel> fetchSubscription(PersonRef me) async {
    await _wait();
    if (failLoads) throw const BillingException(BillingException.failed);
    return SubscriptionModel.fromEntity(_of(me));
  }

  @override
  Future<PlanCatalogModel> fetchPlans(PersonRef me) async {
    await _wait();
    if (failLoads) throw const BillingException(BillingException.failed);
    final usd = scenario == BillingScenario.usd;
    return PlanCatalogModel(
      plans: [
        for (final p in usd ? FakeBilling.usdPlans : FakeBilling.plans)
          ProPlanModel.fromEntity(p),
      ],
      gateway: usd ? PaymentGateway.stripe : PaymentGateway.wompi,
      fromPerMonth: usd ? r'US$ 11,67' : r'$ 29.083',
    );
  }

  @override
  Future<DiscountQuoteModel> quoteCode(
    String code,
    String planId,
    PersonRef me,
  ) async {
    await _wait();
    if (code == FakeBilling.freeCode) {
      return DiscountQuoteModel(
        code: code,
        planId: planId,
        priceToday: r'$ 0',
        free: true,
      );
    }
    final price = FakeBilling.discounted[planId];
    if (code != FakeBilling.discount || price == null) {
      throw const BillingException(BillingException.invalidCode);
    }
    return DiscountQuoteModel(code: code, planId: planId, priceToday: price);
  }

  @override
  Future<PaymentContractsModel> fetchContracts(PersonRef me) async {
    await _wait();
    if (failContracts) {
      throw const BillingException(BillingException.contractsFailed);
    }
    return const PaymentContractsModel(
      regulationUrl: 'https://elsa360.co/legal/reglamento',
      dataPolicyUrl: 'https://elsa360.co/legal/datos',
      processor: 'Wompi',
    );
  }

  @override
  Future<PaymentMethodModel> saveMethod(
    String token,
    PaymentMethodKind kind,
    String label,
    PersonRef me,
  ) async {
    await _wait();
    if (failSaves) throw const BillingException(BillingException.failed);
    return PaymentMethodModel(id: token, kind: kind, label: label);
  }

  @override
  Future<PurchaseOutcome> purchase(
    PurchaseRequestModel request,
    PersonRef me,
  ) async {
    await _wait();
    purchases++;
    if (failSaves) throw const BillingException(BillingException.failed);
    final s = _of(me);
    final plan = _plan(request.planId);
    final method = request.methodId;
    final free = request.code == FakeBilling.freeCode;
    if (!free) {
      if (method == null) throw const BillingException(BillingException.failed);
      if (method.contains('declined')) return PurchaseOutcome.declined;
      if (method.contains('cancel')) return PurchaseOutcome.cancelled;
    }
    final pm = method == null
        ? null
        : PaymentMethod(
            id: method,
            kind: method.startsWith('nq')
                ? PaymentMethodKind.nequi
                : PaymentMethodKind.card,
            label: method.startsWith('nq')
                ? 'Nequi'
                : 'Tarjeta •••• ${method.split('_').last}',
          );

    switch (request.mode) {
      case CheckoutMode.extendTrial:
        if (priceChangeOnExtend) {
          priceChangeOnExtend = false;
          throw const BillingException(BillingException.priceChanged);
        }
        final ext = s.extension;
        if (ext == null) throw const BillingException(BillingException.failed);
        _subs[me.id] = s.copyWith(
          plan: () => plan,
          endsAt: () => ext.endsAt,
          renews: true,
          nextChargeAt: () => ext.chargeFrom,
          nextChargePrice: () => plan.price,
          method: () => pm,
          trialExtended: true,
          trialDaysTotal: ext.endsAt.difference(s.registeredAt).inDays,
          extension: () => null,
        );
        return PurchaseOutcome.active;
      case CheckoutMode.updateMethod:
        _subs[me.id] = s.copyWith(method: () => pm);
        return PurchaseOutcome.active;
      case CheckoutMode.oneTime:
        if (method != null && method.contains('pending')) {
          _subs[me.id] = s.copyWith(pendingPlan: () => plan);
          final after = confirmPendingAfter;
          if (after != null) {
            _confirmTimer?.cancel();
            _confirmTimer = Timer(after, confirmPending);
          }
          return PurchaseOutcome.validating;
        }
        _subs[me.id] = _activate(s, plan, renews: false, method: null);
        return PurchaseOutcome.active;
      case CheckoutMode.subscribe:
        if (method != null && method.contains('pending')) {
          return PurchaseOutcome.declined;
        }
        final status = s.status;
        final busy =
            (status == SubscriptionStatus.trial ||
                status == SubscriptionStatus.active) &&
            s.endsAt != null &&
            _now().isBefore(s.endsAt!);
        if (busy) {
          final until = s.endsAt!.add(Duration(days: plan.days));
          _subs[me.id] = s.copyWith(
            queued: () =>
                QueuedAccess(kind: QueuedKind.paid, until: until, plan: plan),
            renews: !free,
            method: () => pm ?? s.method,
            nextChargeAt: () => free ? null : until,
            nextChargePrice: () => free ? null : plan.price,
            extension: () => null,
          );
          return PurchaseOutcome.queued;
        }
        _subs[me.id] = _activate(s, plan, renews: !free, method: pm);
        return PurchaseOutcome.active;
    }
  }

  @override
  Future<PurchaseOutcome> confirmExternal(
    String reference,
    PersonRef me,
  ) async {
    await _wait();
    purchases++;
    final planId = reference.replaceFirst('stripe_', '');
    _subs[me.id] = _activate(
      _of(me),
      _plan(planId),
      renews: false,
      method: null,
    );
    return PurchaseOutcome.active;
  }

  @override
  Future<void> startTrial(PersonRef me) async {
    await _wait();
    if (failSaves) throw const BillingException(BillingException.failed);
    final s = _of(me);
    _subs[me.id] = s.copyWith(
      status: SubscriptionStatus.trial,
      endsAt: () => _day(14),
      trialDaysUsed: 0,
      trialDaysTotal: 14,
      trialAvailable: false,
    );
  }

  @override
  Future<void> changePlan(String planId, PersonRef me) async {
    await _wait();
    if (failSaves) throw const BillingException(BillingException.failed);
    final s = _of(me);
    final plan = _plan(planId);
    if ((s.scheduledPlan ?? s.plan)?.id == planId) {
      throw const BillingException(BillingException.samePlan);
    }
    _subs[me.id] = s.copyWith(
      scheduledPlan: () => plan.id == s.plan?.id ? null : plan,
      nextChargePrice: () => plan.price,
      renews: true,
      nextChargeAt: () => s.nextChargeAt ?? s.endsAt,
    );
  }

  @override
  Future<void> cancelRenewal(PersonRef me) async {
    await _wait();
    if (failSaves) throw const BillingException(BillingException.failed);
    final s = _of(me);
    _subs[me.id] = s.copyWith(
      renews: false,
      nextChargeAt: () => null,
      nextChargePrice: () => null,
      scheduledPlan: () => null,
    );
  }

  @override
  Future<bool> restore(List<String> receipts, PersonRef me) async {
    await _wait();
    if (failRestore) {
      throw const BillingException(BillingException.restoreFailed);
    }
    if (!receipts.contains(FakeBilling.storeReceipt)) return false;
    _subs[me.id] = _activate(
      _of(me),
      FakeBilling.annual,
      renews: true,
      method: const PaymentMethod(
        id: 'pm_store',
        kind: PaymentMethodKind.card,
        label: 'App Store',
      ),
    );
    return true;
  }

  @override
  Future<DateTime> redeemGift(String code, PersonRef me) async {
    await _wait();
    if (code != FakeBilling.gift) {
      throw const BillingException(BillingException.giftInvalid);
    }
    if (!_giftUsed.add(me.id)) {
      throw const BillingException(BillingException.giftUsed);
    }
    final s = _of(me);
    final pro =
        (s.status == SubscriptionStatus.active ||
            s.status == SubscriptionStatus.trial) &&
        s.endsAt != null &&
        _now().isBefore(s.endsAt!);
    if (pro) {
      final until = s.endsAt!.add(const Duration(days: 14));
      _subs[me.id] = s.copyWith(
        queued: () => QueuedAccess(kind: QueuedKind.gift, until: until),
      );
      return until;
    }
    final until = _day(14);
    _subs[me.id] = s.copyWith(
      status: SubscriptionStatus.active,
      endsAt: () => until,
      renews: false,
      nextChargeAt: () => null,
      nextChargePrice: () => null,
    );
    return until;
  }
}

/// Pasarelas simuladas. La tarjeta nunca se guarda: se convierte en un
/// token según el número (ver [FakeBilling]).
class FakeExternalPayments implements ExternalPaymentsDataSource {
  FakeExternalPayments({
    this.latency = const Duration(milliseconds: 600),
    this.failGateway = false,
    this.closeCheckout = false,
  });

  final Duration latency;

  /// La página en dólares no abre (PAG-011 · Error).
  bool failGateway;

  /// La persona cierra la página en dólares sin pagar.
  bool closeCheckout;

  Future<void> _wait() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
  }

  static String _digits(String v) => v.replaceAll(RegExp(r'\D'), '');

  @override
  Future<String> tokenizeCard(CardDetails card) async {
    await _wait();
    final n = _digits(card.number);
    final last4 = n.substring(n.length - 4);
    final kind = switch (n) {
      _ when n == _digits(FakeBilling.cardDeclined) => 'declined',
      _ when n == _digits(FakeBilling.cardPending) => 'pending',
      _ when n == _digits(FakeBilling.cardCancelled) => 'cancel',
      _ => 'ok',
    };
    return 'tok_${kind}_$last4';
  }

  @override
  Future<NequiRequest> requestNequi(String phone) async {
    await _wait();
    return NequiRequest(id: 'nqr_${_digits(phone)}', phone: _digits(phone));
  }

  @override
  Future<(NequiStatus, String?)> nequiStatus(NequiRequest request) async {
    await _wait();
    final p = request.phone;
    if (p == _digits(FakeBilling.nequiRejected)) {
      return (NequiStatus.rejected, null);
    }
    if (p == _digits(FakeBilling.nequiPending)) {
      return (NequiStatus.pending, null);
    }
    return (NequiStatus.approved, 'nq_ok_${p.substring(p.length - 4)}');
  }

  @override
  Future<String?> openCheckout(String planId, {String? code}) async {
    await _wait();
    if (failGateway) {
      throw const BillingException(BillingException.gatewayFailed);
    }
    if (closeCheckout) return null;
    return 'stripe_$planId';
  }

  @override
  Future<bool> openOrderCheckout(String reference, int amount) async {
    await _wait();
    if (failGateway) {
      throw const BillingException(BillingException.gatewayFailed);
    }
    return !closeCheckout;
  }
}

/// Tienda simulada: [receipts] son las compras anteriores de la cuenta.
class FakeStorePurchases implements StorePurchasesDataSource {
  FakeStorePurchases({this.receipts = const [], this.fail = false});

  List<String> receipts;
  bool fail;

  @override
  Future<List<String>> restorePurchases() async {
    if (fail) throw const BillingException(BillingException.restoreFailed);
    return receipts;
  }
}
