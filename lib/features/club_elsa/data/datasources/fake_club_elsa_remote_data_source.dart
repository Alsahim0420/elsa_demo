import 'dart:math' as math;

import '../../domain/entities/club_elsa.dart';
import '../../domain/entities/club_store.dart';
import '../../domain/services/club_elsa_rules.dart';
import '../models/club_elsa_models.dart';
import 'club_elsa_remote_data_source.dart';

/// Cómo arranca el Club en el simulador.
enum ClubScenario {
  /// Nivel 2, 1.500 puntos de nivel y 8.500 para gastar (CLB-016).
  level2,

  /// Nivel 1: 200 y 200 (CLB-011 · Nivel 1, sin beneficios).
  level1,

  /// Nivel 3: 12.400 de nivel y 12.400 para gastar (bono de carrera).
  level3,

  /// Nivel 4, máximo: 25.000 de nivel y 2.400 para gastar.
  level4,

  /// Sin puntos ni movimientos (CLB-011 · Sin puntos).
  empty,
}

/// Resultado del pago en la pasarela que confirma el servidor.
enum FakePayment { approved, pending, rejected }

/// Servidor del Club ELSA simulado. Cada persona tiene su Club; las fechas
/// son relativas a hoy. El plan lo toma de los derechos de pagos ([pro]),
/// como el backend real.
///
/// **Saldo** ([ClubScenario.level2], por defecto): nivel 2 con 1.500 puntos
/// de nivel; 8.500 para gastar en 4 lotes: **150 vencen en 7 días**, 650 en
/// 26 días, 1.200 y 6.500 más adelante. Saldos de marca: IB Sports 450
/// (Reto Trail IB Sports) y Medivari 120. Otros escenarios: [ClubScenario].
///
/// **Historial**: 45 movimientos de todos los tipos (ganados, canjeados,
/// devueltos, ajustes y un lote vencido), de 10 en 10.
///
/// **Ranking**: 230 personas; yo voy en el puesto 14 (en nivel 2). Con
/// [rankingWithoutMe] no llega mi fila; Freemium ve los 3 primeros y mi
/// fila (lo recorta el caso de uso con los derechos).
///
/// **Puntos que dejaste de ganar**: el mes anterior cerrado (5 retos, 2 sin
/// cumplir); el actual sin cálculo hasta el día 1.
///
/// **Tienda** (precios por plan): Jersey ELSA 2026 (propio, margen
/// $ 75.600), Chaqueta ELSA, Rodada Guatavita y Trotada Cerros Orientales
/// (sin envío), Clínica de ciclismo, Chequeo Medivari (sin descuento de
/// nivel), Medias Medivari, Gorra IB Sports y Bidón IB Sports **agotado**.
/// Con [storeEnabled] en `false`, la tienda está apagada.
///
/// **Pago**: [payment] decide qué responde la pasarela (aprobado,
/// pendiente o rechazado). Los puntos se reservan 30 minutos y solo se
/// descuentan con el pago aprobado; rechazado o cancelado, vuelven.
///
/// **Pedidos**: 1058 en camino, 1042 **entregado hace 2 días** (se puede
/// pedir devolución), 1031 devuelto y 1019 con pago rechazado.
/// [approveReturn] aprueba una devolución: los puntos vuelven a sus lotes
/// con el vencimiento original.
///
/// **Bono de carrera** (nivel 3 y 4): 3 carreras; con [bonusSoldOut] no hay
/// cupo. **Salida gratis**: disponible 80 días.
///
/// **Ganar puntos** (propuesto, decide el servidor): sesión hecha +10,
/// actividad +5, reto cumplido +200, asistencia a evento +40; cada una una
/// sola vez.
///
/// **Referidos**: Andrés Pineda (anual, +100), Camila Rojas (trimestral,
/// +30) y Juliana Ortiz (pendiente). En [ClubScenario.empty], ninguno.
///
/// **Banderas**: [failLoads], [failSaves], [offline] y [latency].
class FakeClubElsaRemoteDataSource implements ClubElsaRemoteDataSource {
  FakeClubElsaRemoteDataSource({
    this.latency = const Duration(milliseconds: 500),
    this.pageSize = 10,
    this.scenario = ClubScenario.level2,
    this.failLoads = false,
    this.failSaves = false,
    this.offline = false,
    this.storeEnabled = true,
    this.payment = FakePayment.approved,
    this.bonusSoldOut = false,
    this.rankingWithoutMe = false,
    this.pro,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration latency;
  final int pageSize;
  ClubScenario scenario;
  bool failLoads;
  bool failSaves;
  bool offline;
  bool storeEnabled;
  FakePayment payment;
  bool bonusSoldOut;
  bool rankingWithoutMe;

  /// ¿Pro? La DI lo toma de los derechos de pagos; sin él, Pro.
  bool Function()? pro;
  final DateTime Function() _now;

  bool _pro() => pro?.call() ?? true;

  static const ibSports = BrandModel(id: 'b-ib', name: 'IB Sports');
  static const medivari = BrandModel(id: 'b-medivari', name: 'Medivari');
  static const jerseyId = 'p-jersey';
  static const capId = 'p-gorra';
  static const socksId = 'p-medias';
  static const bottleId = 'p-bidon';
  static const deliveredOrderId = 'o-1042';
  static const shippedOrderId = 'o-1058';

  /// Puntos que da cada cosa (propuesto).
  static const earnPoints = {
    'session': 10,
    'activity': 5,
    'challenge': 200,
    'event': 40,
    'referral': 0,
  };

  final Map<String, _World> _worlds = {};
  int _ids = 0;

  _World _of(String personId) =>
      _worlds.putIfAbsent(personId, () => _World.seed(scenario, _now()));

  Future<void> _wait({bool fail = false}) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (offline) throw const ClubElsaException(ClubElsaException.offline);
    if (fail) throw const ClubElsaException(ClubElsaException.failed);
  }

  Never _throw(String code) => throw ClubElsaException(code);

  DateTime get _today {
    final n = _now();
    return DateTime(n.year, n.month, n.day);
  }

  // ── Puntos ──────────────────────────────────────────────────────────────

  ClubBalanceModel _balance(_World w) {
    final now = _now();
    final lots = [
      for (final l in w.lots)
        if (l.points > 0 && now.isBefore(l.expiresAt)) l,
    ];
    return ClubBalanceModel(
      spendable: lots
          .where((l) => l.brand == null)
          .fold(0, (a, l) => a + l.points),
      levelPoints: w.levelPoints,
      lots: lots,
      storeEnabled: storeEnabled,
      updatedAt: now,
    );
  }

  @override
  Future<ClubBalanceModel> fetchBalance(String personId) async {
    await _wait(fail: failLoads);
    return _balance(_of(personId));
  }

  void _earn(_World w, int points, String title, {String detail = ''}) {
    final now = _now();
    w.lots.add(
      PointLotModel(
        id: 'l-${++_ids}',
        points: points,
        expiresAt: PointsRules.expiryOf(_today),
      ),
    );
    w.levelPoints += points;
    w.movements.insert(
      0,
      PointMovementModel(
        id: 'm-${++_ids}',
        kind: MovementKind.earned,
        points: points,
        title: title,
        detail: detail,
        at: now,
      ),
    );
  }

  @override
  Future<ClubBalanceModel> sync(
    String personId,
    String source,
    String id,
  ) async {
    await _wait(fail: failLoads);
    final w = _of(personId);
    final points = earnPoints[source] ?? 0;
    if (points > 0 && w.synced.add('$source/$id')) {
      _earn(w, points, switch (source) {
        'session' => 'Sesión completada',
        'activity' => 'Actividad registrada',
        'challenge' => 'Reto cumplido',
        _ => 'Asistencia a evento',
      });
    }
    return _balance(w);
  }

  (List<T>, String?) _page<T>(List<T> all, String? cursor) {
    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = start + pageSize;
    return (
      all.skip(start).take(pageSize).toList(),
      end < all.length ? '$end' : null,
    );
  }

  @override
  Future<MovementPageModel> fetchMovements(
    String personId,
    MovementFilter filter, {
    String? cursor,
  }) async {
    await _wait(fail: failLoads);
    final all = [
      for (final m in _of(personId).movements)
        if (switch (filter) {
          MovementFilter.all => true,
          MovementFilter.earned => m.kind == MovementKind.earned,
          MovementFilter.redeemed => m.kind == MovementKind.redeemed,
        })
          m,
    ];
    final (items, next) = _page(all, cursor);
    return MovementPageModel(items: items, nextCursor: next);
  }

  static const _rankNames = [
    'Camila Torres', 'Mateo Vargas', 'Valentina Ríos', 'Santiago Peña', //
    'Daniela Mora', 'Julián Castaño', 'Sofía Duarte', 'Andrés Salazar',
    'Mariana Quintero', 'Felipe Mesa', 'Lucía Arango', 'Tomás Patiño',
    'Isabela Uribe',
  ];

  @override
  Future<RankingPageModel> fetchRanking(
    String personId, {
    String? cursor,
  }) async {
    await _wait(fail: failLoads);
    final w = _of(personId);
    if (w.levelPoints == 0) return const RankingPageModel();
    const total = 230;
    const myPosition = 14;
    const top = [31200, 27850, 24400, 19760, 18120];
    int pointsAt(int pos) => pos <= top.length
        ? top[pos - 1]
        : pos < myPosition
        ? 18120 - (pos - 5) * 1800
        : pos == myPosition
        ? w.levelPoints
        : math.max(0, w.levelPoints - (pos - myPosition) * 6);
    RankingEntryModel entry(int pos) {
      final me = pos == myPosition;
      final points = pointsAt(pos);
      return RankingEntryModel(
        position: pos,
        personId: me ? personId : 'r-$pos',
        name: me
            ? w.name
            : pos <= _rankNames.length
            ? _rankNames[pos - 1]
            : 'Deportista $pos',
        level: LevelRules.of(points).number,
        points: points,
        isMe: me,
      );
    }

    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = math.min(start + pageSize, total);
    return RankingPageModel(
      entries: [for (var p = start + 1; p <= end; p++) entry(p)],
      me: rankingWithoutMe ? null : entry(myPosition),
      nextCursor: end < total ? '$end' : null,
    );
  }

  @override
  Future<MissedPointsMonthModel> fetchMissedPoints(
    String personId,
    DateTime month,
  ) async {
    await _wait(fail: failLoads);
    final n = _now();
    final current = DateTime(n.year, n.month);
    if (!month.isBefore(current)) {
      return MissedPointsMonthModel(
        month: month,
        closed: false,
        readyOn: MissedPointsRules.readyOn(month),
      );
    }
    DateTime day(int d) => DateTime(month.year, month.month, d);
    return MissedPointsMonthModel(
      month: month,
      closed: true,
      challenges: [
        const MissedChallengeModel(
          title: 'Correr 100 km',
          points: 200,
          reached: false,
          done: 78,
          target: 100,
        ),
        MissedChallengeModel(
          title: 'Una salida de 15 km',
          points: 15,
          reached: true,
          reachedAt: day(9),
        ),
        const MissedChallengeModel(
          title: '20 actividades de 20 minutos',
          points: 80,
          reached: false,
          done: 17,
          target: 20,
          unit: MissedUnit.activities,
        ),
        MissedChallengeModel(
          title: 'Caminar 48 km',
          points: 24,
          reached: true,
          reachedAt: day(21),
        ),
        const MissedChallengeModel(
          title: 'Constancia con el plan 20 %',
          points: 30,
          reached: true,
          done: 46,
          target: 20,
          unit: MissedUnit.percent,
        ),
      ],
    );
  }

  // ── Beneficios ──────────────────────────────────────────────────────────

  @override
  Future<FreeRideModel> fetchFreeRide(String personId) async {
    await _wait(fail: failLoads);
    return _of(personId).ride;
  }

  @override
  Future<FreeRideModel> claimFreeRide(String personId) async {
    await _wait(fail: failSaves);
    final w = _of(personId);
    final level = LevelRules.of(w.levelPoints);
    if (!_pro() || level.valueOf(BenefitKind.freeRide) == null) {
      _throw(ClubElsaException.notEligible);
    }
    if (bonusSoldOut) _throw(ClubElsaException.quotaExhausted);
    if (w.ride.code != null) _throw(ClubElsaException.alreadyClaimed);
    return w.ride = FreeRideModel(
      code: 'SALIDA-${1000 + ++_ids}',
      nextAt: addMonths(_today, PerkRules.freeRideMonths),
    );
  }

  @override
  Future<RaceBonusOfferModel> fetchRaceBonus(String personId) async {
    await _wait(fail: failLoads);
    final w = _of(personId);
    final level = LevelRules.of(w.levelPoints);
    final n = _now();
    return RaceBonusOfferModel(
      amount: level.valueOf(BenefitKind.raceBonus) ?? 100000,
      cost: PerkRules.bonusCost(level),
      races: [
        BonusRaceModel(
          id: 'r-media-bogota',
          name: 'Media Maratón de Bogotá',
          date: DateTime(n.year + 1, 7, 26),
        ),
        BonusRaceModel(
          id: 'r-nairo',
          name: 'Gran Fondo Nairo Quintana',
          date: DateTime(n.year + 1, 10, 10),
        ),
        BonusRaceModel(
          id: 'r-medellin',
          name: 'Maratón de Medellín',
          date: DateTime(n.year + 1, 9, 12),
        ),
      ],
      soldOut: bonusSoldOut,
      nextQuotaAt: DateTime(n.year, n.month + 1),
      lastIssued: w.bonus,
    );
  }

  /// Descuenta [points] de los lotes generales (el que vence antes
  /// primero). Devuelve lo consumido de cada lote.
  List<(PointLotModel, int)> _consume(_World w, int points, {String? brandId}) {
    final consumed = PointsRules.consume(
      [for (final l in w.lots) l.toEntity()],
      points,
      _now(),
      brandId: brandId,
    );
    if (consumed == null) _throw(ClubElsaException.insufficientPoints);
    final out = <(PointLotModel, int)>[];
    for (final (lot, taken) in consumed) {
      final i = w.lots.indexWhere((l) => l.id == lot.id);
      final m = w.lots[i];
      out.add((m, taken));
      w.lots[i] = PointLotModel(
        id: m.id,
        points: m.points - taken,
        earned: m.earned ?? m.points,
        expiresAt: m.expiresAt,
        brand: m.brand,
        source: m.source,
      );
    }
    return out;
  }

  void _restore(_World w, List<(PointLotModel, int)> consumed) {
    for (final (lot, taken) in consumed) {
      final i = w.lots.indexWhere((l) => l.id == lot.id);
      final m = w.lots[i];
      w.lots[i] = PointLotModel(
        id: m.id,
        points: m.points + taken,
        earned: m.earned,
        expiresAt: m.expiresAt,
        brand: m.brand,
        source: m.source,
      );
    }
  }

  @override
  Future<BonusCodeModel> issueRaceBonus(String personId, String raceId) async {
    await _wait(fail: failSaves);
    final offer = await fetchRaceBonus(personId);
    final w = _of(personId);
    final block = PerkRules.bonusBlock(
      pro: _pro(),
      balance: _balance(w).toEntity(),
      offer: offer.toEntity(),
      now: _now(),
    );
    switch (block) {
      case null:
        break;
      case PerkBlock.notPro || PerkBlock.level:
        _throw(ClubElsaException.notEligible);
      case PerkBlock.points:
        _throw(ClubElsaException.insufficientPoints);
      case PerkBlock.period:
        _throw(ClubElsaException.alreadyClaimed);
      case PerkBlock.soldOut:
        _throw(ClubElsaException.quotaExhausted);
    }
    final race = offer.races.firstWhere(
      (r) => r.id == raceId,
      orElse: () => _throw(ClubElsaException.notFound),
    );
    _consume(w, offer.cost);
    w.movements.insert(
      0,
      PointMovementModel(
        id: 'm-${++_ids}',
        kind: MovementKind.redeemed,
        points: -offer.cost,
        title: 'Bono de carrera · ${race.name}',
        at: _now(),
      ),
    );
    final next = PerkRules.nextBonusAt(_today);
    return w.bonus = BonusCodeModel(
      race: race,
      code: 'ELSA-GFNQ-${7000 + ++_ids}',
      validUntil: next,
      nextAvailableAt: next,
    );
  }

  @override
  Future<ReferralsModel> fetchReferrals(String personId) async {
    await _wait(fail: failLoads);
    final n = _now();
    return ReferralsModel(
      rewards: const {
        ReferralPlan.monthly: 10,
        ReferralPlan.quarterly: 30,
        ReferralPlan.semiannual: 60,
        ReferralPlan.annual: 100,
      },
      referrals: scenario == ClubScenario.empty
          ? const []
          : [
              ClubReferralModel(
                name: 'Andrés Pineda',
                registeredAt: n.subtract(const Duration(days: 20)),
                plan: ReferralPlan.annual,
                points: 100,
                paidAt: n.subtract(const Duration(days: 8)),
              ),
              ClubReferralModel(
                name: 'Camila Rojas',
                registeredAt: n.subtract(const Duration(days: 40)),
                plan: ReferralPlan.quarterly,
                points: 30,
                paidAt: n.subtract(const Duration(days: 22)),
              ),
              ClubReferralModel(
                name: 'Juliana Ortiz',
                registeredAt: n.subtract(const Duration(days: 3)),
              ),
            ],
    );
  }

  // ── Tienda ──────────────────────────────────────────────────────────────

  static const _catalog = [
    ProductModel(
      id: jerseyId,
      name: 'Jersey ELSA 2026',
      category: ProductCategory.jersey,
      description:
          'Jersey oficial de ciclismo, fabricado con IB Sports. Tallas S a '
          'XXL.',
      listPrice: 189000,
      freemiumPrice: 189000,
      proPrice: 170100,
      margin: 75600,
      sizes: ['S', 'M', 'L', 'XL', 'XXL'],
    ),
    ProductModel(
      id: 'p-chaqueta',
      name: 'Chaqueta ELSA rompevientos',
      category: ProductCategory.jersey,
      description: 'Chaqueta liviana para rodar con viento y lluvia.',
      listPrice: 260000,
      freemiumPrice: 260000,
      proPrice: 234000,
      margin: 98000,
      sizes: ['S', 'M', 'L', 'XL'],
    ),
    ProductModel(
      id: 'p-guatavita',
      name: 'Rodada Guatavita',
      category: ProductCategory.rides,
      description: 'Rodada guiada de 90 km con hidratación y foto.',
      listPrice: 85000,
      freemiumPrice: 85000,
      proPrice: 76500,
      margin: 30000,
      physical: false,
    ),
    ProductModel(
      id: 'p-cerros',
      name: 'Trotada Cerros Orientales',
      category: ProductCategory.runs,
      description: 'Trote de montaña de 12 km con guía.',
      listPrice: 45000,
      freemiumPrice: 45000,
      proPrice: 40500,
      margin: 15000,
      physical: false,
    ),
    ProductModel(
      id: 'p-clinica',
      name: 'Clínica de ciclismo',
      category: ProductCategory.experiences,
      description: 'Medio día con un entrenador: técnica, cambios y curvas.',
      listPrice: 150000,
      freemiumPrice: 150000,
      proPrice: 135000,
      margin: 60000,
      physical: false,
    ),
    ProductModel(
      id: 'p-chequeo',
      name: 'Chequeo Medivari',
      category: ProductCategory.allies,
      brand: medivari,
      description: 'Valoración física y de recuperación.',
      listPrice: 120000,
      freemiumPrice: 120000,
      proPrice: 120000,
      physical: false,
    ),
    ProductModel(
      id: socksId,
      name: 'Medias Medivari compresión',
      category: ProductCategory.allies,
      brand: medivari,
      description: 'Medias de compresión para recuperar.',
      listPrice: 54000,
      freemiumPrice: 51300,
      proPrice: 48600,
      sizes: ['S', 'M', 'L'],
    ),
    ProductModel(
      id: capId,
      name: 'Gorra IB Sports Trail',
      category: ProductCategory.allies,
      brand: ibSports,
      description: 'Gorra liviana para trail.',
      listPrice: 90000,
      freemiumPrice: 81000,
      proPrice: 76500,
    ),
    ProductModel(
      id: bottleId,
      name: 'Bidón IB Sports 750 ml',
      category: ProductCategory.allies,
      brand: ibSports,
      listPrice: 32000,
      freemiumPrice: 32000,
      proPrice: 30000,
      stock: 0,
    ),
  ];

  ProductModel _product(String id) => _catalog.firstWhere(
    (p) => p.id == id,
    orElse: () => _throw(ClubElsaException.notFound),
  );

  @override
  Future<List<ProductModel>> fetchCatalog(
    String personId, {
    ProductCategory? category,
  }) async {
    await _wait(fail: failLoads);
    return [
      for (final p in _catalog)
        if (category == null || p.category == category) p,
    ];
  }

  @override
  Future<ProductModel> fetchProduct(String personId, String id) async {
    await _wait(fail: failLoads);
    return _product(id);
  }

  @override
  Future<CartModel> fetchCart(String personId) async {
    await _wait(fail: failLoads);
    return CartModel(lines: _of(personId).cart);
  }

  @override
  Future<CartModel> addToCart(
    String personId,
    String productId,
    String? size,
  ) async {
    await _wait(fail: failSaves);
    final p = _product(productId);
    if (p.stock <= 0) _throw(ClubElsaException.outOfStock);
    final w = _of(personId);
    final i = w.cart.indexWhere(
      (l) => l.product.id == productId && l.size == size,
    );
    if (i >= 0) {
      final l = w.cart[i];
      w.cart[i] = CartLineModel(
        id: l.id,
        product: p,
        size: size,
        quantity: l.quantity + 1,
      );
    } else {
      w.cart.add(CartLineModel(id: 'cl-${++_ids}', product: p, size: size));
    }
    return CartModel(lines: w.cart);
  }

  @override
  Future<CartModel> removeFromCart(String personId, String lineId) async {
    await _wait(fail: failSaves);
    final w = _of(personId)..cart.removeWhere((l) => l.id == lineId);
    return CartModel(lines: w.cart);
  }

  @override
  Future<CartModel> clearCart(String personId) async {
    await _wait(fail: failSaves);
    _of(personId).cart.clear();
    return const CartModel();
  }

  PointsQuote _quote(_World w, {required bool usePoints}) => PriceRules.quote(
    [for (final l in w.cart) l.toEntity()],
    _balance(w).toEntity(),
    _now(),
    pro: _pro(),
    usePoints: usePoints,
  );

  @override
  Future<PointsQuoteModel> quote(
    String personId, {
    required bool usePoints,
  }) async {
    await _wait(fail: failLoads);
    final q = _quote(_of(personId), usePoints: usePoints);
    return PointsQuoteModel(
      subtotal: q.subtotal,
      pointsCap: q.pointsCap,
      pointsUsed: q.pointsUsed,
      brandPointsUsed: q.brandPointsUsed,
      blocked: q.blocked,
    );
  }

  @override
  Future<OrderModel> placeOrder(
    String personId, {
    required bool usePoints,
    required int expectedMoney,
  }) async {
    await _wait(fail: failSaves);
    if (!storeEnabled) _throw(ClubElsaException.storeDisabled);
    final w = _of(personId);
    if (w.cart.isEmpty) _throw(ClubElsaException.notFound);
    final q = _quote(w, usePoints: usePoints);
    if (usePoints && q.blocked != null) _throw(ClubElsaException.notEligible);
    if (q.money != expectedMoney) _throw(ClubElsaException.priceChanged);
    final pro = _pro();
    final level = LevelRules.of(w.levelPoints);
    final brandId = w.cart
        .map((l) => l.product.brand?.id)
        .firstWhere((b) => b != null, orElse: () => null);
    final reserved = q.totalPoints == 0
        ? const <(PointLotModel, int)>[]
        : _consume(w, q.totalPoints, brandId: brandId);
    final id = 'o-${1100 + ++_ids}';
    final now = _now();
    final order = OrderModel(
      id: id,
      number: '${1100 + _ids}',
      lines: [
        for (final l in w.cart)
          for (var i = 0; i < l.quantity; i++)
            OrderLineModel(
              name: l.product.name,
              size: l.size,
              brand: l.product.brand,
              listPrice: l.product.listPrice,
              price: PriceRules.unitPrice(
                l.product.toEntity(),
                pro: pro,
                level: level,
              ),
              discountPercent: l.product.brand == null
                  ? PriceRules.levelDiscount(level, pro: pro)
                  : 0,
            ),
      ],
      status: OrderStatus.awaitingPayment,
      createdAt: now,
      subtotal: q.subtotal,
      pointsUsed: q.totalPoints,
      money: q.money,
      reference: 'wompi-$id',
      reservedUntil: now.add(OrderRules.reserve),
    );
    w.orders.insert(0, order);
    w.reserved[id] = reserved;
    return order;
  }

  int _orderIndex(_World w, String id) {
    final i = w.orders.indexWhere((o) => o.id == id);
    if (i < 0) _throw(ClubElsaException.notFound);
    return i;
  }

  @override
  Future<OrderModel> confirmPayment(String personId, String orderId) async {
    await _wait(fail: failLoads);
    final w = _of(personId);
    final i = _orderIndex(w, orderId);
    final o = w.orders[i];
    if (o.status != OrderStatus.awaitingPayment &&
        o.status != OrderStatus.paymentPending) {
      return o;
    }
    final outcome = o.money == 0 ? FakePayment.approved : payment;
    switch (outcome) {
      case FakePayment.approved:
        w.cart.clear();
        if (o.pointsUsed > 0) {
          w.movements.insert(
            0,
            PointMovementModel(
              id: 'm-${++_ids}',
              kind: MovementKind.redeemed,
              points: -o.pointsUsed,
              title: 'Pedido ${o.number}',
              detail: o.toEntity().title,
              at: _now(),
            ),
          );
        }
        return w.orders[i] = o.copyWith(
          status: OrderStatus.paid,
          paidAt: _now(),
        );
      case FakePayment.pending:
        return w.orders[i] = o.copyWith(status: OrderStatus.paymentPending);
      case FakePayment.rejected:
        _restore(w, w.reserved.remove(orderId) ?? const []);
        return w.orders[i] = o.copyWith(status: OrderStatus.paymentRejected);
    }
  }

  @override
  Future<OrderModel> cancelOrder(String personId, String orderId) async {
    await _wait(fail: failSaves);
    final w = _of(personId);
    final i = _orderIndex(w, orderId);
    final o = w.orders[i];
    if (o.status == OrderStatus.awaitingPayment) {
      _restore(w, w.reserved.remove(orderId) ?? const []);
    } else if (o.status != OrderStatus.paymentRejected) {
      _throw(ClubElsaException.notEligible);
    }
    return w.orders[i] = o.copyWith(status: OrderStatus.cancelled);
  }

  @override
  Future<List<OrderModel>> fetchOrders(String personId) async {
    await _wait(fail: failLoads);
    return List.of(_of(personId).orders);
  }

  @override
  Future<OrderModel> fetchOrder(String personId, String id) async {
    await _wait(fail: failLoads);
    final w = _of(personId);
    return w.orders[_orderIndex(w, id)];
  }

  @override
  Future<OrderModel> requestReturn(
    String personId,
    String orderId,
    ReturnReason reason,
    String detail,
  ) async {
    await _wait(fail: failSaves);
    final w = _of(personId);
    final i = _orderIndex(w, orderId);
    final o = w.orders[i];
    if (!OrderRules.canRequestReturn(o.toEntity(), _now())) {
      _throw(ClubElsaException.returnWindowClosed);
    }
    return w.orders[i] = o.copyWith(
      status: OrderStatus.returnRequested,
      returnReason: reason,
      returnRequestedAt: _now(),
    );
  }

  /// ELSA aprueba la devolución (back office): los puntos vuelven a sus
  /// lotes con el vencimiento original.
  void approveReturn(String personId, String orderId) {
    final w = _of(personId);
    final i = _orderIndex(w, orderId);
    final o = w.orders[i];
    _restore(w, w.reserved.remove(orderId) ?? const []);
    if (o.pointsUsed > 0) {
      w.movements.insert(
        0,
        PointMovementModel(
          id: 'm-${++_ids}',
          kind: MovementKind.returned,
          points: o.pointsUsed,
          title: 'Devolución del pedido ${o.number}',
          at: _now(),
        ),
      );
    }
    w.orders[i] = o.copyWith(status: OrderStatus.returned);
  }

  /// Llega el nombre de la persona (para su fila del ranking).
  void setName(String personId, String name) => _of(personId).name = name;
}

/// El Club de una persona en el simulador.
class _World {
  _World({required this.levelPoints, required this.lots});

  factory _World.seed(ClubScenario s, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    DateTime inDays(int d) => today.add(Duration(days: d));
    const ib = FakeClubElsaRemoteDataSource.ibSports;
    const med = FakeClubElsaRemoteDataSource.medivari;
    final brand = [
      PointLotModel(
        id: 'l-ib',
        points: 450,
        expiresAt: inDays(355),
        brand: ib,
        source: 'Reto Trail IB Sports',
      ),
      PointLotModel(
        id: 'l-med',
        points: 120,
        expiresAt: inDays(400),
        brand: med,
        source: 'Reto Recupérate Medivari',
      ),
    ];
    final w = switch (s) {
      ClubScenario.level2 => _World(
        levelPoints: 1500,
        lots: [
          PointLotModel(id: 'l-1', points: 150, expiresAt: inDays(7)),
          PointLotModel(id: 'l-2', points: 650, expiresAt: inDays(26)),
          PointLotModel(id: 'l-3', points: 1200, expiresAt: inDays(300)),
          PointLotModel(id: 'l-4', points: 6500, expiresAt: inDays(520)),
          ...brand,
        ],
      ),
      ClubScenario.level1 => _World(
        levelPoints: 200,
        lots: [PointLotModel(id: 'l-1', points: 200, expiresAt: inDays(500))],
      ),
      ClubScenario.level3 => _World(
        levelPoints: 12400,
        lots: [
          PointLotModel(id: 'l-1', points: 2400, expiresAt: inDays(120)),
          PointLotModel(id: 'l-2', points: 10000, expiresAt: inDays(480)),
          ...brand,
        ],
      ),
      ClubScenario.level4 => _World(
        levelPoints: 25000,
        lots: [
          PointLotModel(id: 'l-1', points: 2400, expiresAt: inDays(200)),
          ...brand,
        ],
      ),
      ClubScenario.empty => _World(levelPoints: 0, lots: []),
    };
    // Un lote ya vencido (no cuenta en el saldo).
    if (s != ClubScenario.empty) {
      w.lots.add(
        PointLotModel(id: 'l-old', points: 120, expiresAt: inDays(-54)),
      );
      w.movements.addAll(_movements(today));
      w.orders.addAll(_orders(today));
    }
    w.ride = FreeRideModel(availableUntil: inDays(80));
    return w;
  }

  static List<PointMovementModel> _movements(DateTime today) {
    DateTime ago(int d) => today.subtract(Duration(days: d));
    final base = [
      PointMovementModel(
        id: 'm-a',
        kind: MovementKind.earned,
        points: 450,
        title: 'Reto Correr 100 km',
        at: ago(2),
      ),
      PointMovementModel(
        id: 'm-b',
        kind: MovementKind.redeemed,
        points: -900,
        title: 'Pedido en IB Sports',
        at: ago(7),
      ),
      PointMovementModel(
        id: 'm-c',
        kind: MovementKind.earned,
        points: 267,
        title: 'Reto Pedalear 400 km',
        at: ago(13),
      ),
      PointMovementModel(
        id: 'm-d',
        kind: MovementKind.returned,
        points: 300,
        title: 'Devolución del pedido 1031',
        at: ago(20),
      ),
      PointMovementModel(
        id: 'm-e',
        kind: MovementKind.adjusted,
        points: 50,
        title: 'Ajuste de ELSA por error de registro',
        at: ago(38),
      ),
      PointMovementModel(
        id: 'm-f',
        kind: MovementKind.expired,
        points: -120,
        title: 'Lote de 120 puntos vencido',
        at: ago(54),
      ),
      PointMovementModel(
        id: 'm-g',
        kind: MovementKind.earned,
        points: 40,
        title: 'Rodada ELSA con IB Sports',
        detail: 'Asistencia con QR',
        at: ago(60),
      ),
      PointMovementModel(
        id: 'm-h',
        kind: MovementKind.earned,
        points: 30,
        title: 'Referido Camila Rojas',
        detail: 'Plan trimestral',
        at: ago(62),
      ),
    ];
    return [
      ...base,
      for (var i = 0; i < 37; i++)
        PointMovementModel(
          id: 'm-x$i',
          kind: i % 4 == 3 ? MovementKind.redeemed : MovementKind.earned,
          points: i % 4 == 3 ? -(100 + i * 5) : 20 + i * 3,
          title: i % 4 == 3 ? 'Pedido ${900 + i}' : 'Sesión completada',
          at: ago(65 + i * 3),
        ),
    ];
  }

  static List<OrderModel> _orders(DateTime today) {
    DateTime ago(int d) => today.subtract(Duration(days: d));
    const ib = FakeClubElsaRemoteDataSource.ibSports;
    const med = FakeClubElsaRemoteDataSource.medivari;
    return [
      OrderModel(
        id: FakeClubElsaRemoteDataSource.shippedOrderId,
        number: '1058',
        lines: const [
          OrderLineModel(
            name: 'Jersey ELSA 2026',
            size: 'L',
            listPrice: 189000,
            price: 170100,
            discountPercent: 10,
          ),
        ],
        status: OrderStatus.shipped,
        createdAt: ago(3),
        subtotal: 170100,
        pointsUsed: 6804,
        money: 102060,
        paidAt: ago(3),
        shippedAt: ago(1),
        carrier: 'IB Sports',
        tracking: '70455120',
        estimatedAt: today.add(const Duration(days: 4)),
      ),
      OrderModel(
        id: FakeClubElsaRemoteDataSource.deliveredOrderId,
        number: '1042',
        lines: const [
          OrderLineModel(
            name: 'Medias Medivari compresión',
            size: 'M',
            brand: med,
            listPrice: 54000,
            price: 48600,
          ),
        ],
        status: OrderStatus.delivered,
        createdAt: ago(8),
        subtotal: 48600,
        pointsUsed: 300,
        money: 45600,
        paidAt: ago(8),
        shippedAt: ago(6),
        carrier: 'Medivari',
        tracking: '70452318',
        deliveredAt: ago(2),
      ),
      OrderModel(
        id: 'o-1031',
        number: '1031',
        lines: const [
          OrderLineModel(
            name: 'Gorra IB Sports Trail',
            brand: ib,
            listPrice: 90000,
            price: 76500,
          ),
        ],
        status: OrderStatus.returned,
        createdAt: ago(40),
        subtotal: 76500,
        money: 76500,
        paidAt: ago(40),
        deliveredAt: ago(34),
        returnReason: ReturnReason.sizeDoesNotFit,
      ),
      OrderModel(
        id: 'o-1019',
        number: '1019',
        lines: const [
          OrderLineModel(
            name: 'Bidón IB Sports 750 ml',
            brand: ib,
            listPrice: 32000,
            price: 32000,
          ),
        ],
        status: OrderStatus.paymentRejected,
        createdAt: ago(55),
        subtotal: 32000,
        money: 32000,
      ),
    ];
  }

  int levelPoints;
  final List<PointLotModel> lots;
  final List<PointMovementModel> movements = [];
  final List<CartLineModel> cart = [];
  final List<OrderModel> orders = [];
  final Map<String, List<(PointLotModel, int)>> reserved = {};
  final Set<String> synced = {};
  FreeRideModel ride = const FreeRideModel();
  BonusCodeModel? bonus;
  String name = 'Tú';
}
