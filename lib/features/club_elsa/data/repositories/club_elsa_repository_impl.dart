import 'dart:async';

import '../../../../core/domain/cursor_page.dart';
import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/club_elsa.dart';
import '../../domain/entities/club_elsa_change.dart';
import '../../domain/entities/club_elsa_failure.dart';
import '../../domain/entities/club_store.dart';
import '../../domain/repositories/club_elsa_repository.dart';
import '../datasources/club_elsa_remote_data_source.dart';
import '../models/club_elsa_models.dart';

/// Guarda el último saldo y el carrito que respondió el servidor y los
/// publica en [changes]. Al cambiar de cuenta se olvida todo.
class ClubElsaRepositoryImpl implements ClubElsaRepository {
  ClubElsaRepositoryImpl({
    required this._remote,
    required this._viewer,
    this._share = const UnavailableReferralShare(),
  });

  final ClubElsaRemoteDataSource _remote;
  final PersonRef? Function() _viewer;
  final ReferralShare _share;
  final _changes = StreamController<ClubElsaChange>.broadcast();

  String? _owner;
  ClubBalance? _balance;

  @override
  Stream<ClubElsaChange> get changes => _changes.stream;

  @override
  ClubBalance? get balance {
    final me = _viewer();
    return me != null && me.id == _owner ? _balance : null;
  }

  String _me() {
    final me = _viewer();
    if (me == null) throw const ClubElsaFailure(ClubElsaFailureType.notLoaded);
    if (_owner != me.id) {
      _owner = me.id;
      _balance = null;
    }
    return me.id;
  }

  static ClubElsaFailure _failure(
    Object e,
    ClubElsaFailureType fallback,
  ) => switch (e) {
    ClubElsaFailure() => e,
    ClubElsaException(:final code) => ClubElsaFailure(switch (code) {
      ClubElsaException.offline => ClubElsaFailureType.offline,
      ClubElsaException.notFound => ClubElsaFailureType.notFound,
      ClubElsaException.notEligible => ClubElsaFailureType.notEligible,
      ClubElsaException.insufficientPoints =>
        ClubElsaFailureType.insufficientPoints,
      ClubElsaException.storeDisabled => ClubElsaFailureType.storeDisabled,
      ClubElsaException.outOfStock => ClubElsaFailureType.outOfStock,
      ClubElsaException.quotaExhausted => ClubElsaFailureType.quotaExhausted,
      ClubElsaException.alreadyClaimed => ClubElsaFailureType.alreadyClaimed,
      ClubElsaException.returnWindowClosed =>
        ClubElsaFailureType.returnWindowClosed,
      ClubElsaException.priceChanged => ClubElsaFailureType.priceChanged,
      _ => fallback,
    }),
    _ => const ClubElsaFailure(ClubElsaFailureType.unknown),
  };

  Future<Result<T>> _run<T>(
    Future<T> Function(String me) action, [
    ClubElsaFailureType fallback = ClubElsaFailureType.loadFailed,
  ]) async {
    try {
      return Ok(await action(_me()));
    } catch (e) {
      return Err(_failure(e, fallback));
    }
  }

  Future<Result<T>> _save<T>(Future<T> Function(String me) action) =>
      _run(action, ClubElsaFailureType.saveFailed);

  ClubBalance _publishBalance(ClubBalanceModel m) {
    final b = m.toEntity();
    _balance = b;
    _changes.add(ClubBalanceChanged(b));
    return b;
  }

  Cart _publishCart(CartModel m) {
    final c = m.toEntity();
    _changes.add(ClubCartChanged(c));
    return c;
  }

  Order _publishOrder(OrderModel m) {
    final o = m.toEntity();
    _changes.add(ClubOrderUpdated(o));
    return o;
  }

  /// Tras mover puntos (pedido, bono): el saldo se vuelve a pedir.
  Future<void> _refreshBalance(String me) async {
    try {
      _publishBalance(await _remote.fetchBalance(me));
    } catch (_) {
      // Se verá al volver a cargar.
    }
  }

  // ── Puntos ──────────────────────────────────────────────────────────────

  @override
  Future<Result<ClubBalance>> getBalance() =>
      _run((me) async => _publishBalance(await _remote.fetchBalance(me)));

  @override
  Future<Result<ClubBalance>> syncBalance(EarnSource source, String id) => _run(
    (me) async => _publishBalance(await _remote.sync(me, source.name, id)),
  );

  @override
  Future<Result<CursorPage<PointMovement>>> getMovements(
    MovementFilter filter, {
    String? cursor,
  }) => _run((me) async {
    final p = await _remote.fetchMovements(me, filter, cursor: cursor);
    return CursorPage(
      items: [for (final m in p.items) m.toEntity()],
      nextCursor: p.nextCursor,
    );
  });

  @override
  Future<Result<RankingPage>> getRanking({String? cursor}) => _run(
    (me) async => (await _remote.fetchRanking(me, cursor: cursor)).toEntity(),
  );

  @override
  Future<Result<MissedPointsMonth>> getMissedPoints(DateTime month) => _run(
    (me) async => (await _remote.fetchMissedPoints(me, month)).toEntity(),
  );

  // ── Beneficios ──────────────────────────────────────────────────────────

  @override
  Future<Result<FreeRide>> getFreeRide() =>
      _run((me) async => (await _remote.fetchFreeRide(me)).toEntity());

  @override
  Future<Result<FreeRide>> claimFreeRide() =>
      _save((me) async => (await _remote.claimFreeRide(me)).toEntity());

  @override
  Future<Result<RaceBonusOffer>> getRaceBonus() =>
      _run((me) async => (await _remote.fetchRaceBonus(me)).toEntity());

  @override
  Future<Result<BonusCode>> issueRaceBonus(String raceId) => _save((me) async {
    final code = (await _remote.issueRaceBonus(me, raceId)).toEntity();
    await _refreshBalance(me);
    return code;
  });

  // ── Referidos ───────────────────────────────────────────────────────────

  @override
  Future<Result<ReferralInfo>> getReferrals() =>
      _run((me) async => (await _remote.fetchReferrals(me)).toEntity(''));

  @override
  Future<Result<void>> shareReferral(String text) async {
    try {
      if (await _share.share(text)) return const Ok(null);
    } catch (_) {
      // Igual que no disponible.
    }
    return const Err(ClubElsaFailure(ClubElsaFailureType.shareUnavailable));
  }

  // ── Tienda ──────────────────────────────────────────────────────────────

  @override
  Future<Result<List<Product>>> getCatalog({ProductCategory? category}) => _run(
    (me) async => [
      for (final p in await _remote.fetchCatalog(me, category: category))
        p.toEntity(),
    ],
  );

  @override
  Future<Result<Product>> getProduct(String id) =>
      _run((me) async => (await _remote.fetchProduct(me, id)).toEntity());

  @override
  Future<Result<Cart>> getCart() =>
      _run((me) async => _publishCart(await _remote.fetchCart(me)));

  @override
  Future<Result<Cart>> addToCart(Product product, {String? size}) => _save(
    (me) async => _publishCart(await _remote.addToCart(me, product.id, size)),
  );

  @override
  Future<Result<Cart>> removeFromCart(String lineId) => _save(
    (me) async => _publishCart(await _remote.removeFromCart(me, lineId)),
  );

  @override
  Future<Result<Cart>> clearCart() =>
      _save((me) async => _publishCart(await _remote.clearCart(me)));

  @override
  Future<Result<PointsQuote>> quoteCart({required bool usePoints}) => _run(
    (me) async => (await _remote.quote(me, usePoints: usePoints)).toEntity(),
  );

  @override
  Future<Result<Order>> placeOrder({
    required bool usePoints,
    required int expectedMoney,
  }) => _save((me) async {
    final o = _publishOrder(
      await _remote.placeOrder(
        me,
        usePoints: usePoints,
        expectedMoney: expectedMoney,
      ),
    );
    await _refreshBalance(me);
    return o;
  });

  @override
  Future<Result<Order>> confirmPayment(String orderId) => _run((me) async {
    final o = _publishOrder(await _remote.confirmPayment(me, orderId));
    await _refreshBalance(me);
    if (o.status == OrderStatus.paid) {
      _publishCart(await _remote.fetchCart(me));
    }
    return o;
  });

  @override
  Future<Result<Order>> cancelOrder(String orderId) => _save((me) async {
    final o = _publishOrder(await _remote.cancelOrder(me, orderId));
    await _refreshBalance(me);
    return o;
  });

  // ── Pedidos ─────────────────────────────────────────────────────────────

  @override
  Future<Result<List<Order>>> getOrders() => _run(
    (me) async => [for (final o in await _remote.fetchOrders(me)) o.toEntity()],
  );

  @override
  Future<Result<Order>> getOrder(String id) =>
      _run((me) async => (await _remote.fetchOrder(me, id)).toEntity());

  @override
  Future<Result<Order>> requestReturn(
    String orderId,
    ReturnReason reason, {
    String detail = '',
  }) => _save(
    (me) async =>
        _publishOrder(await _remote.requestReturn(me, orderId, reason, detail)),
  );

  void dispose() => _changes.close();
}
