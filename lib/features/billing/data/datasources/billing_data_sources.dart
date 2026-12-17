import '../../../../core/domain/person_ref.dart';
import '../../domain/entities/payment.dart';
import '../../domain/repositories/billing_repository.dart';
import '../models/billing_models.dart';

/// Error de pagos; el repositorio lo traduce a `BillingFailure`.
class BillingException implements Exception {
  const BillingException(this.code);

  static const offline = 'offline';
  static const failed = 'failed';
  static const contractsFailed = 'contracts_failed';
  static const invalidCode = 'invalid_code';
  static const giftInvalid = 'gift_invalid';
  static const giftUsed = 'gift_used';
  static const priceChanged = 'price_changed';
  static const samePlan = 'same_plan';
  static const gatewayFailed = 'gateway_failed';
  static const restoreFailed = 'restore_failed';
  static const busy = 'busy';

  final String code;

  @override
  String toString() => 'BillingException($code)';
}

/// Backend de suscripciones (contrato en docs/arquitectura.md · «Pagos y
/// suscripción»). Es la fuente de verdad: confirma cobros con la pasarela
/// o la tienda y decide los derechos. Lanza [BillingException]. La persona
/// viaja solo para el simulador.
abstract interface class BillingRemoteDataSource {
  Future<SubscriptionModel> fetchSubscription(PersonRef me);
  Future<PlanCatalogModel> fetchPlans(PersonRef me);
  Future<DiscountQuoteModel> quoteCode(
    String code,
    String planId,
    PersonRef me,
  );
  Future<PaymentContractsModel> fetchContracts(PersonRef me);

  /// Inscribe el medio con el token de la pasarela.
  Future<PaymentMethodModel> saveMethod(
    String token,
    PaymentMethodKind kind,
    String label,
    PersonRef me,
  );

  /// Cobra con el medio inscrito (o activa sin cobro con un código).
  Future<PurchaseOutcome> purchase(PurchaseRequestModel request, PersonRef me);

  /// Registra un pago hecho en la página de la pasarela en dólares.
  Future<PurchaseOutcome> confirmExternal(String reference, PersonRef me);
  Future<void> startTrial(PersonRef me);
  Future<void> changePlan(String planId, PersonRef me);
  Future<void> cancelRenewal(PersonRef me);

  /// Valida recibos de App Store o Google Play; `true` si devolvió Pro.
  Future<bool> restore(List<String> receipts, PersonRef me);
  Future<DateTime> redeemGift(String code, PersonRef me);
}

/// Pasarelas externas (Wompi: tarjeta y Nequi; Stripe: dólares). Los datos
/// de la tarjeta van directo a la pasarela y vuelve un token: ni la app ni
/// el backend de ELSA los guardan.
abstract interface class ExternalPaymentsDataSource {
  /// Token de un solo uso de la tarjeta.
  Future<String> tokenizeCard(CardDetails card);
  Future<NequiRequest> requestNequi(String phone);
  Future<(NequiStatus, String?)> nequiStatus(NequiRequest request);

  /// Abre la página de pago en dólares; vuelve la referencia si se pagó,
  /// `null` si la persona la cerró.
  Future<String?> openCheckout(String planId, {String? code});

  /// Abre la página de Wompi para pagar la parte en dinero de un pedido de
  /// la tienda del Club ELSA ([reference] la crea el backend del Club).
  /// `true` si la persona terminó en la pasarela; `false` si la cerró. Quien
  /// confirma el pago es el backend, no la app.
  Future<bool> openOrderCheckout(String reference, int amount);
}

/// App Store / Google Play: solo para restaurar (PAG-017).
abstract interface class StorePurchasesDataSource {
  /// Recibos de compras anteriores de esta cuenta de la tienda.
  Future<List<String>> restorePurchases();
}
