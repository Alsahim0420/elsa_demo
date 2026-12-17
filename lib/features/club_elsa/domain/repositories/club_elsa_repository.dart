import '../../../../core/domain/cursor_page.dart';
import '../../../../core/error/result.dart';
import '../entities/club_elsa.dart';
import '../entities/club_elsa_change.dart';
import '../entities/club_store.dart';

/// Lo que puede haber dado puntos: la app solo avisa y pide el saldo; el
/// backend decide.
enum EarnSource { session, activity, challenge, event, referral }

/// Club ELSA y su tienda. Todo devuelve [Result] con `ClubElsaFailure`.
/// El saldo y el nivel se actualizan solo con lo que responde el servidor
/// y se publican en [changes].
abstract interface class ClubElsaRepository {
  Stream<ClubElsaChange> get changes;

  /// Lo último que respondió el servidor.
  ClubBalance? get balance;

  // ── Puntos ────────────────────────────────────────────────────────────
  Future<Result<ClubBalance>> getBalance();

  /// Pide el saldo tras algo que pudo dar puntos ([source] + [id]).
  Future<Result<ClubBalance>> syncBalance(EarnSource source, String id);
  Future<Result<CursorPage<PointMovement>>> getMovements(
    MovementFilter filter, {
    String? cursor,
  });
  Future<Result<RankingPage>> getRanking({String? cursor});
  Future<Result<MissedPointsMonth>> getMissedPoints(DateTime month);

  // ── Beneficios ────────────────────────────────────────────────────────
  Future<Result<FreeRide>> getFreeRide();
  Future<Result<FreeRide>> claimFreeRide();
  Future<Result<RaceBonusOffer>> getRaceBonus();
  Future<Result<BonusCode>> issueRaceBonus(String raceId);

  // ── Referidos ─────────────────────────────────────────────────────────
  Future<Result<ReferralInfo>> getReferrals();

  /// Compartir fuera de la app (hoy no disponible: se copia).
  Future<Result<void>> shareReferral(String text);

  // ── Tienda ────────────────────────────────────────────────────────────
  Future<Result<List<Product>>> getCatalog({ProductCategory? category});
  Future<Result<Product>> getProduct(String id);
  Future<Result<Cart>> getCart();
  Future<Result<Cart>> addToCart(Product product, {String? size});
  Future<Result<Cart>> removeFromCart(String lineId);
  Future<Result<Cart>> clearCart();

  /// El servidor confirma precios y puntos antes de pagar.
  Future<Result<PointsQuote>> quoteCart({required bool usePoints});

  /// Crea el pedido con los puntos reservados (30 minutos).
  Future<Result<Order>> placeOrder({
    required bool usePoints,
    required int expectedMoney,
  });

  /// Pide al servidor el estado del pago tras la pasarela.
  Future<Result<Order>> confirmPayment(String orderId);
  Future<Result<Order>> cancelOrder(String orderId);

  // ── Pedidos ───────────────────────────────────────────────────────────
  Future<Result<List<Order>>> getOrders();
  Future<Result<Order>> getOrder(String id);
  Future<Result<Order>> requestReturn(
    String orderId,
    ReturnReason reason, {
    String detail = '',
  });
}
