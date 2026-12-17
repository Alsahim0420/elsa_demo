import '../../domain/entities/club_elsa.dart';
import '../../domain/entities/club_store.dart';
import '../models/club_elsa_models.dart';

/// Error del servidor del Club; el repositorio lo traduce a
/// `ClubElsaFailure`.
class ClubElsaException implements Exception {
  const ClubElsaException(this.code);

  static const offline = 'offline';
  static const failed = 'failed';
  static const notFound = 'not_found';
  static const notEligible = 'not_eligible';
  static const insufficientPoints = 'insufficient_points';
  static const storeDisabled = 'store_disabled';
  static const outOfStock = 'out_of_stock';
  static const quotaExhausted = 'quota_exhausted';
  static const alreadyClaimed = 'already_claimed';
  static const returnWindowClosed = 'return_window_closed';
  static const priceChanged = 'price_changed';

  final String code;

  @override
  String toString() => 'ClubElsaException($code)';
}

/// Servidor del Club ELSA (contrato en docs/arquitectura.md · «Club
/// ELSA»). Es la fuente de verdad de saldos, lotes, niveles, precios por
/// plan, carrito y pedidos. Lanza [ClubElsaException]. La persona va en la
/// sesión; [personId] viaja solo para el simulador.
abstract interface class ClubElsaRemoteDataSource {
  Future<ClubBalanceModel> fetchBalance(String personId);

  /// «Pasó algo que puede dar puntos»: el servidor lo revisa y devuelve el
  /// saldo (no otorga nada que no corresponda; repetir no suma dos veces).
  Future<ClubBalanceModel> sync(String personId, String source, String id);
  Future<MovementPageModel> fetchMovements(
    String personId,
    MovementFilter filter, {
    String? cursor,
  });
  Future<RankingPageModel> fetchRanking(String personId, {String? cursor});
  Future<MissedPointsMonthModel> fetchMissedPoints(
    String personId,
    DateTime month,
  );

  Future<FreeRideModel> fetchFreeRide(String personId);
  Future<FreeRideModel> claimFreeRide(String personId);
  Future<RaceBonusOfferModel> fetchRaceBonus(String personId);
  Future<BonusCodeModel> issueRaceBonus(String personId, String raceId);

  Future<ReferralsModel> fetchReferrals(String personId);

  Future<List<ProductModel>> fetchCatalog(
    String personId, {
    ProductCategory? category,
  });
  Future<ProductModel> fetchProduct(String personId, String id);
  Future<CartModel> fetchCart(String personId);
  Future<CartModel> addToCart(String personId, String productId, String? size);
  Future<CartModel> removeFromCart(String personId, String lineId);
  Future<CartModel> clearCart(String personId);
  Future<PointsQuoteModel> quote(String personId, {required bool usePoints});

  /// Crea el pedido y reserva los puntos. Si el dinero no coincide con
  /// [expectedMoney], responde `price_changed`.
  Future<OrderModel> placeOrder(
    String personId, {
    required bool usePoints,
    required int expectedMoney,
  });

  /// Estado del pago según la pasarela. Solo con el pago aprobado
  /// descuenta los puntos reservados.
  Future<OrderModel> confirmPayment(String personId, String orderId);
  Future<OrderModel> cancelOrder(String personId, String orderId);
  Future<List<OrderModel>> fetchOrders(String personId);
  Future<OrderModel> fetchOrder(String personId, String id);
  Future<OrderModel> requestReturn(
    String personId,
    String orderId,
    ReturnReason reason,
    String detail,
  );
}

/// Compartir el código de referido fuera de la app. Hoy no hay paquete
/// (`share_plus`, por decidir): la app copia el enlace.
abstract interface class ReferralShare {
  /// `false` si no está disponible.
  Future<bool> share(String text);
}

class UnavailableReferralShare implements ReferralShare {
  const UnavailableReferralShare();

  @override
  Future<bool> share(String text) async => false;
}
