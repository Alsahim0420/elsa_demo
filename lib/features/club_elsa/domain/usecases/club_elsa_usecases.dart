import '../../../../core/domain/cursor_page.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../auth/domain/usecases/get_my_referral_code.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/domain/usecases/billing_usecases.dart';
import '../entities/club_elsa.dart';
import '../entities/club_elsa_change.dart';
import '../entities/club_elsa_failure.dart';
import '../entities/club_store.dart';
import '../repositories/club_elsa_repository.dart';
import '../services/club_elsa_rules.dart';
import '../validators/club_elsa_validators.dart';

Err<T> _fail<T>(ClubElsaFailureType t) => Err(ClubElsaFailure(t));

/// Cambios del Club (saldo, carrito y pedidos) y el último saldo.
class WatchClubElsa {
  const WatchClubElsa(this._repository);
  final ClubElsaRepository _repository;

  Stream<ClubElsaChange> call() => _repository.changes;

  ClubBalance? get balance => _repository.balance;
}

/// Hora del Club (inyectable): las pantallas la usan para «Faltan N días».
class ClubClock {
  const ClubClock(this._now);
  final Clock _now;

  DateTime call() => _now();
}

/// ¿Pro? Siempre por los derechos de pagos (nunca por su cuenta).
class ClubPlan {
  const ClubPlan(this._has, this._watch);
  final HasEntitlement _has;
  final WatchEntitlements _watch;

  bool get pro => _has(ProFeature.clubBenefits);
  bool get fullRanking => _has(ProFeature.fullRanking);

  Stream<bool> watch() => _watch().map((e) => e.has(ProFeature.clubBenefits));
}

class GetClubBalance extends UseCase<ClubBalance, NoParams> {
  const GetClubBalance(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<ClubBalance>> call(NoParams params) => _repository.getBalance();
}

/// Tras una sesión, actividad, reto, evento o referido: el servidor decide
/// si dio puntos y devuelve el saldo.
class SyncClubBalance extends UseCase<ClubBalance, (EarnSource, String)> {
  const SyncClubBalance(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<ClubBalance>> call((EarnSource, String) p) =>
      _repository.syncBalance(p.$1, p.$2);
}

class MovementsParams {
  const MovementsParams(this.filter, {this.cursor});
  final MovementFilter filter;
  final String? cursor;
}

class GetPointMovements
    extends UseCase<CursorPage<PointMovement>, MovementsParams> {
  const GetPointMovements(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<CursorPage<PointMovement>>> call(MovementsParams p) =>
      _repository.getMovements(p.filter, cursor: p.cursor);
}

/// Ranking del Club. Freemium ve los primeros y su fila (el servidor ya lo
/// limita; aquí no se piden más páginas).
class GetClubRanking extends UseCase<RankingPage, String?> {
  const GetClubRanking(this._repository, this._plan);
  final ClubElsaRepository _repository;
  final ClubPlan _plan;

  @override
  Future<Result<RankingPage>> call(String? cursor) async {
    if (cursor != null && !_plan.fullRanking) {
      return _fail(ClubElsaFailureType.notEligible);
    }
    final r = await _repository.getRanking(cursor: cursor);
    if (r case Ok(:final value) when !_plan.fullRanking) {
      // Freemium ve los 3 primeros y su fila.
      return Ok(
        RankingPage(
          entries: value.entries.take(3).toList(),
          me: value.me,
          limited: true,
        ),
      );
    }
    return r;
  }
}

class GetMissedPoints extends UseCase<MissedPointsMonth, DateTime> {
  const GetMissedPoints(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<MissedPointsMonth>> call(DateTime month) =>
      _repository.getMissedPoints(DateTime(month.year, month.month));
}

class GetFreeRide extends UseCase<FreeRide, NoParams> {
  const GetFreeRide(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<FreeRide>> call(NoParams params) => _repository.getFreeRide();
}

class ClaimFreeRide extends UseCase<FreeRide, FreeRide> {
  const ClaimFreeRide(this._repository, this._plan, this._clock);
  final ClubElsaRepository _repository;
  final ClubPlan _plan;
  final Clock _clock;

  @override
  Future<Result<FreeRide>> call(FreeRide ride) async {
    final level = LevelRules.of(_repository.balance?.levelPoints ?? 0);
    final block = PerkRules.freeRideBlock(
      pro: _plan.pro,
      level: level,
      ride: ride,
      now: _clock(),
    );
    if (block != null) return _fail(_perk(block));
    return _repository.claimFreeRide();
  }
}

ClubElsaFailureType _perk(PerkBlock b) => switch (b) {
  PerkBlock.notPro || PerkBlock.level => ClubElsaFailureType.notEligible,
  PerkBlock.points => ClubElsaFailureType.insufficientPoints,
  PerkBlock.period => ClubElsaFailureType.alreadyClaimed,
  PerkBlock.soldOut => ClubElsaFailureType.quotaExhausted,
};

class GetRaceBonus extends UseCase<RaceBonusOffer, NoParams> {
  const GetRaceBonus(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<RaceBonusOffer>> call(NoParams params) =>
      _repository.getRaceBonus();
}

class IssueRaceBonus extends UseCase<BonusCode, (RaceBonusOffer, String)> {
  IssueRaceBonus(this._repository, this._plan, this._clock);
  final ClubElsaRepository _repository;
  final ClubPlan _plan;
  final Clock _clock;
  bool _running = false;

  @override
  Future<Result<BonusCode>> call((RaceBonusOffer, String) p) async {
    if (_running) return _fail(ClubElsaFailureType.busy);
    final block = PerkRules.bonusBlock(
      pro: _plan.pro,
      balance: _repository.balance ?? ClubBalance.empty,
      offer: p.$1,
      now: _clock(),
    );
    if (block != null) return _fail(_perk(block));
    _running = true;
    try {
      return await _repository.issueRaceBonus(p.$2);
    } finally {
      _running = false;
    }
  }
}

/// Referidos con mi código de auth (`LookupReferral` lo valida al
/// registrarse).
class GetReferrals extends UseCase<ReferralInfo, NoParams> {
  const GetReferrals(this._repository, this._code);
  final ClubElsaRepository _repository;
  final GetMyReferralCode _code;

  @override
  Future<Result<ReferralInfo>> call(NoParams params) async {
    final code = await _code(const NoParams());
    final r = await _repository.getReferrals();
    return switch ((code, r)) {
      (Ok(value: final c), Ok(:final value)) => Ok(
        ReferralInfo(
          code: c,
          rewards: value.rewards,
          referrals: value.referrals,
        ),
      ),
      (Err(:final failure), _) => Err(failure),
      (_, Err(:final failure)) => Err(failure),
    };
  }
}

class ShareReferral extends UseCase<void, String> {
  const ShareReferral(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<void>> call(String text) => _repository.shareReferral(text);
}

class GetCatalog extends UseCase<List<Product>, ProductCategory?> {
  const GetCatalog(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<List<Product>>> call(ProductCategory? category) =>
      _repository.getCatalog(category: category);
}

class GetProduct extends UseCase<Product, String> {
  const GetProduct(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<Product>> call(String id) => _repository.getProduct(id);
}

class GetCart extends UseCase<Cart, NoParams> {
  const GetCart(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<Cart>> call(NoParams params) => _repository.getCart();
}

class AddToCart extends UseCase<Cart, (Product, String?)> {
  const AddToCart(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<Cart>> call((Product, String?) p) async {
    if (ClubElsaValidators.size(p.$1, p.$2) != null) {
      return _fail(ClubElsaFailureType.invalid);
    }
    if (p.$1.soldOut) return _fail(ClubElsaFailureType.outOfStock);
    return _repository.addToCart(p.$1, size: p.$2);
  }
}

class RemoveFromCart extends UseCase<Cart, String> {
  const RemoveFromCart(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<Cart>> call(String lineId) =>
      _repository.removeFromCart(lineId);
}

class ClearCart extends UseCase<Cart, NoParams> {
  const ClearCart(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<Cart>> call(NoParams params) => _repository.clearCart();
}

/// «Usar mis puntos»: previsualiza con la regla pura (sin servidor).
class PreviewPoints {
  const PreviewPoints(this._repository, this._plan, this._clock);
  final ClubElsaRepository _repository;
  final ClubPlan _plan;
  final Clock _clock;

  PointsQuote call(Cart cart, {required bool usePoints}) => PriceRules.quote(
    cart.lines,
    _repository.balance ?? ClubBalance.empty,
    _clock(),
    pro: _plan.pro,
    usePoints: usePoints,
  );
}

/// El backend confirma el precio final antes de pagar.
class QuoteCart extends UseCase<PointsQuote, bool> {
  const QuoteCart(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<PointsQuote>> call(bool usePoints) =>
      _repository.quoteCart(usePoints: usePoints);
}

/// Pagar: crea el pedido con los puntos reservados, abre Wompi (pagos y
/// suscripción) por la parte en dinero y pide al backend el resultado. El
/// pedido solo queda pagado con el pago aprobado y los puntos descontados
/// por el servidor. Un segundo toque mientras se paga no hace nada.
class CheckoutCart extends UseCase<Order, PointsQuote> {
  CheckoutCart(this._repository, this._payExternally);
  final ClubElsaRepository _repository;
  final PayOrderExternally _payExternally;
  bool _running = false;

  @override
  Future<Result<Order>> call(PointsQuote quote) async {
    if (_running) return _fail(ClubElsaFailureType.busy);
    _running = true;
    try {
      final placed = await _repository.placeOrder(
        usePoints: quote.totalPoints > 0,
        expectedMoney: quote.money,
      );
      if (placed case Err(:final failure)) return Err(failure);
      return await _pay((placed as Ok<Order>).value);
    } finally {
      _running = false;
    }
  }

  Future<Result<Order>> _pay(Order order) async {
    if (order.money > 0) {
      final ref = order.reference ?? order.id;
      final paid = await _payExternally((ref, order.money));
      switch (paid) {
        case Err():
          return _fail(ClubElsaFailureType.gatewayFailed);
        // Cerró la pasarela: el pedido queda por pagar con los puntos
        // reservados.
        case Ok(value: false):
          return Ok(order);
        case Ok():
          break;
      }
    }
    return _repository.confirmPayment(order.id);
  }
}

/// Volver a pagar un pedido que quedó por pagar.
class PayOrder extends UseCase<Order, Order> {
  PayOrder(this._repository, this._payExternally, this._clock);
  final ClubElsaRepository _repository;
  final PayOrderExternally _payExternally;
  final Clock _clock;
  bool _running = false;

  @override
  Future<Result<Order>> call(Order order) async {
    if (!OrderRules.canPay(order, _clock())) {
      return _fail(ClubElsaFailureType.notEligible);
    }
    if (_running) return _fail(ClubElsaFailureType.busy);
    _running = true;
    try {
      if (order.money > 0) {
        final paid = await _payExternally((
          order.reference ?? order.id,
          order.money,
        ));
        if (paid is Err) return _fail(ClubElsaFailureType.gatewayFailed);
        if (paid case Ok(value: false)) return Ok(order);
      }
      return await _repository.confirmPayment(order.id);
    } finally {
      _running = false;
    }
  }
}

class CancelOrder extends UseCase<Order, Order> {
  const CancelOrder(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<Order>> call(Order order) async {
    if (!OrderRules.canCancel(order)) {
      return _fail(ClubElsaFailureType.notEligible);
    }
    return _repository.cancelOrder(order.id);
  }
}

class GetOrders extends UseCase<List<Order>, NoParams> {
  const GetOrders(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<List<Order>>> call(NoParams params) => _repository.getOrders();
}

class GetOrder extends UseCase<Order, String> {
  const GetOrder(this._repository);
  final ClubElsaRepository _repository;

  @override
  Future<Result<Order>> call(String id) => _repository.getOrder(id);
}

class ReturnParams {
  const ReturnParams(this.order, this.reason, {this.detail = ''});
  final Order order;
  final ReturnReason? reason;
  final String detail;
}

class RequestReturn extends UseCase<Order, ReturnParams> {
  const RequestReturn(this._repository, this._clock);
  final ClubElsaRepository _repository;
  final Clock _clock;

  @override
  Future<Result<Order>> call(ReturnParams p) async {
    if (ClubElsaValidators.reason(p.reason) != null ||
        ClubElsaValidators.detail(p.reason, p.detail) != null) {
      return _fail(ClubElsaFailureType.invalid);
    }
    if (!OrderRules.canRequestReturn(p.order, _clock())) {
      return _fail(ClubElsaFailureType.returnWindowClosed);
    }
    return _repository.requestReturn(
      p.order.id,
      p.reason!,
      detail: p.detail.trim(),
    );
  }
}
