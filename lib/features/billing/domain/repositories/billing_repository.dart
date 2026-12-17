import '../../../../core/error/result.dart';
import '../entities/payment.dart';
import '../entities/pro_plan.dart';
import '../entities/subscription.dart';

/// Lo último que se sabe de la suscripción. [verifying]: se compró y el
/// servidor todavía no confirma los nuevos derechos.
class BillingSnapshot {
  const BillingSnapshot({required this.subscription, this.verifying = false});

  final Subscription subscription;
  final bool verifying;
}

/// Qué se compra (PAG-007 a PAG-012).
class PurchaseRequest {
  const PurchaseRequest({
    required this.planId,
    required this.mode,
    this.methodId,
    this.code,
  });

  final String planId;
  final CheckoutMode mode;

  /// Medio inscrito o token de la pasarela; `null` si el código deja el
  /// cobro en cero.
  final String? methodId;
  final String? code;
}

/// Estado de una solicitud a Nequi.
enum NequiStatus { pending, approved, rejected }

/// Suscripción, planes, medios de pago y compras. El servidor es la fuente
/// de verdad: la app nunca da Pro por su cuenta, espera a que el servidor
/// lo confirme ([verifyPurchase]). Los cambios salen en [changes] para que
/// las funciones se desbloqueen sin recargar.
abstract interface class BillingRepository {
  Stream<BillingSnapshot> get changes;
  BillingSnapshot? get current;

  /// Pide la suscripción al servidor y la publica.
  Future<Result<Subscription>> refresh();

  /// Tras una compra: marca «verificando», pide la suscripción hasta que
  /// el servidor la confirme y la publica.
  Future<Result<Subscription>> verifyPurchase();

  Future<Result<PlanCatalog>> getPlans();
  Future<Result<DiscountQuote>> applyCode(String code, String planId);
  Future<Result<PaymentContracts>> getContracts();

  /// La tarjeta va a la pasarela y vuelve un medio (la app no la guarda).
  Future<Result<PaymentMethod>> registerCard(CardDetails card);
  Future<Result<NequiRequest>> requestNequi(String phone);

  /// «Ya la aprobé»: pregunta a Nequi. Aprobada → medio inscrito.
  Future<Result<(NequiStatus, PaymentMethod?)>> checkNequi(NequiRequest r);

  /// Stripe en dólares: se abre su página y vuelve el resultado.
  Future<Result<PurchaseOutcome>> payExternally(String planId, {String? code});

  /// Pago externo de un pedido (Wompi). `true` si se terminó en la
  /// pasarela; el resultado lo confirma el backend dueño del pedido.
  Future<Result<bool>> payOrder(String reference, int amount);

  Future<Result<PurchaseOutcome>> purchase(PurchaseRequest request);

  /// Empieza la prueba de 14 días sin tarjeta (variante de PAG-003).
  Future<Result<void>> startTrial();

  /// Plan del próximo cobro (PAG-014).
  Future<Result<void>> changePlan(String planId);
  Future<Result<void>> cancelRenewal();

  /// App Store o Google Play (PAG-017).
  Future<Result<RestoreOutcome>> restore();

  /// Código de regalo (PAG-005): hasta cuándo queda Pro.
  Future<Result<DateTime>> redeemGift(String code);

  /// Datos de la persona que cambió de cuenta: se olvida lo de memoria.
  void clear();
}
