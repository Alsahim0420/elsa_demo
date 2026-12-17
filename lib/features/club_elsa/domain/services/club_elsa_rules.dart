import 'dart:math' as math;

import '../entities/club_elsa.dart';
import '../entities/club_store.dart';

/// Reglas puras del Club ELSA (configuración versión 3, CLB-031). La app las
/// usa para explicar y previsualizar; quien otorga, descuenta y devuelve
/// puntos es el backend, que aplica las mismas.

/// Suma meses respetando el fin de mes (31 ene + 1 mes = 28 feb).
DateTime addMonths(DateTime d, int months) {
  final y = d.year + (d.month - 1 + months) ~/ 12;
  final m = (d.month - 1 + months) % 12 + 1;
  final last = DateTime(y, m + 1, 0).day;
  return DateTime(y, m, math.min(d.day, last), d.hour, d.minute);
}

/// Lotes, saldos y vencimientos.
abstract final class PointsRules {
  /// Los puntos para gastar vencen a los 18 meses (CLB-031).
  static const spendableMonths = 18;

  /// Los de retos de marca, a los 12 meses.
  static const brandMonths = 12;

  /// Aviso «vencen en N días» (CLB-012 · Aviso de vencimiento).
  static const warnDays = 7;

  /// Lista de «Por vencer» (propuesto: los próximos 18 meses, todo).
  static bool _alive(PointLot l, DateTime now) =>
      l.points > 0 && now.isBefore(l.expiresAt);

  /// Saldo para gastar general vigente.
  static int spendable(List<PointLot> lots, DateTime now) => lots
      .where((l) => !l.isBrand && _alive(l, now))
      .fold(0, (a, l) => a + l.points);

  /// Saldo vigente de cada marca (id → puntos).
  static Map<String, int> byBrand(List<PointLot> lots, DateTime now) {
    final out = <String, int>{};
    for (final l in lots) {
      if (l.isBrand && _alive(l, now)) {
        out.update(l.brand!.id, (v) => v + l.points, ifAbsent: () => l.points);
      }
    }
    return out;
  }

  /// Saldos por marca para mostrar, con su vencimiento más próximo.
  static List<BrandBalance> brandBalances(List<PointLot> lots, DateTime now) {
    final out = <String, BrandBalance>{};
    for (final l in sortByExpiry(lots.where((l) => l.isBrand), now)) {
      final b = out[l.brand!.id];
      out[l.brand!.id] = BrandBalance(
        brand: l.brand!,
        points: (b?.points ?? 0) + l.points,
        source: b?.source ?? l.source,
        expiresAt: b?.expiresAt ?? l.expiresAt,
      );
    }
    return out.values.toList();
  }

  /// Vigentes, del que vence antes al que vence después.
  static List<PointLot> sortByExpiry(Iterable<PointLot> lots, DateTime now) => [
    for (final l in lots)
      if (_alive(l, now)) l,
  ]..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));

  /// Lotes generales por vencer, en orden («Por vencer»).
  static List<PointLot> expiring(List<PointLot> lots, DateTime now) =>
      sortByExpiry(lots.where((l) => !l.isBrand), now);

  /// Puntos que vencen dentro de [warnDays] (para el aviso); 0 si ninguno.
  static int expiringSoon(List<PointLot> lots, DateTime now) => expiring(
    lots,
    now,
  ).where((l) => daysLeft(l, now) <= warnDays).fold(0, (a, l) => a + l.points);

  /// Días que faltan para que venza (por fecha de calendario).
  static int daysLeft(PointLot l, DateTime now) {
    final a = DateTime(now.year, now.month, now.day);
    final b = DateTime(l.expiresAt.year, l.expiresAt.month, l.expiresAt.day);
    return b.difference(a).inDays;
  }

  /// Qué lotes se consumen al canjear [points]: primero los de [brandId] (si
  /// la compra es de esa marca), luego los generales; en cada grupo, el que
  /// vence antes. `null` si no alcanzan.
  static List<(PointLot, int)>? consume(
    List<PointLot> lots,
    int points,
    DateTime now, {
    String? brandId,
  }) {
    final brand = brandId == null
        ? const <PointLot>[]
        : sortByExpiry(lots.where((l) => l.brand?.id == brandId), now);
    final general = sortByExpiry(lots.where((l) => !l.isBrand), now);
    var left = points;
    final out = <(PointLot, int)>[];
    for (final l in [...brand, ...general]) {
      if (left <= 0) break;
      final take = math.min(l.points, left);
      out.add((l, take));
      left -= take;
    }
    return left > 0 ? null : out;
  }

  /// Vencimiento de un lote ganado en [at].
  static DateTime expiryOf(DateTime at, {bool brand = false}) =>
      addMonths(at, brand ? brandMonths : spendableMonths);
}

/// Niveles y progreso (por puntos de nivel, acumulados; propuesto: no
/// vencen).
abstract final class LevelRules {
  static const levels = [
    ClubLevel(number: 1, from: 0, benefits: []),
    ClubLevel(
      number: 2,
      from: 1000,
      benefits: [
        LevelBenefit(BenefitKind.coachChats, 20),
        LevelBenefit(BenefitKind.freeRide),
        LevelBenefit(BenefitKind.levelDiscount, 10),
        LevelBenefit(BenefitKind.redeem),
      ],
    ),
    ClubLevel(
      number: 3,
      from: 10000,
      benefits: [
        LevelBenefit(BenefitKind.coachChats, 30),
        LevelBenefit(BenefitKind.freeRide),
        LevelBenefit(BenefitKind.levelDiscount, 20),
        LevelBenefit(BenefitKind.raceBonus, 100000),
        LevelBenefit(BenefitKind.weeklyReport),
      ],
    ),
    ClubLevel(
      number: 4,
      from: 20000,
      benefits: [
        LevelBenefit(BenefitKind.coachChats, 60),
        LevelBenefit(BenefitKind.levelDiscount, 30),
        LevelBenefit(BenefitKind.raceBonus, 200000),
        LevelBenefit(BenefitKind.freeRide),
      ],
    ),
  ];

  static ClubLevel of(int levelPoints) =>
      levels.lastWhere((l) => levelPoints >= l.from, orElse: () => levels[0]);

  static ClubLevel? nextOf(ClubLevel level) =>
      level.number < levels.length ? levels[level.number] : null;

  static LevelProgress progress(int levelPoints) {
    final level = of(levelPoints);
    final next = nextOf(level);
    if (next == null) {
      return LevelProgress(level: level, next: null, fraction: 1, missing: 0);
    }
    final span = next.from - level.from;
    final done = levelPoints - level.from;
    return LevelProgress(
      level: level,
      next: next,
      fraction: (done / span).clamp(0, 1).toDouble(),
      missing: next.from - levelPoints,
    );
  }

  /// Los beneficios que se muestran: los del nivel, o los del siguiente si
  /// el nivel no trae ninguno («Beneficios del nivel 2»).
  static ClubLevel shownBenefits(int levelPoints) {
    final level = of(levelPoints);
    return level.benefits.isEmpty ? (nextOf(level) ?? level) : level;
  }
}

/// Precios, topes y mezcla de puntos y dinero.
abstract final class PriceRules {
  /// Canje desde 1.000 puntos y desde el nivel 2.
  static const minRedeem = 1000;
  static const minLevel = 2;

  /// Tope por producto: 40 % del precio (o el margen en productos propios).
  static const capPercent = 40;

  /// Tope por compra.
  static const proPurchaseCap = 200000;
  static const freemiumPurchaseCap = 20000;

  static int levelDiscount(ClubLevel level, {required bool pro}) =>
      pro ? level.valueOf(BenefitKind.levelDiscount) ?? 0 : 0;

  /// Precio de una unidad para la persona.
  static int unitPrice(
    Product p, {
    required bool pro,
    required ClubLevel level,
  }) {
    if (!p.own) return pro ? p.proPrice : p.freemiumPrice;
    if (!pro) return p.freemiumPrice;
    final d = levelDiscount(level, pro: true);
    return p.listPrice - (p.listPrice * d / 100).round();
  }

  /// Hasta cuánto dinero se puede pagar con puntos en una unidad.
  static int unitCap(Product p, int price) {
    final pct = (price * capPercent / 100).floor();
    final margin = p.margin;
    return p.own && margin != null ? math.min(pct, margin) : pct;
  }

  static int purchaseCap({required bool pro}) =>
      pro ? proPurchaseCap : freemiumPurchaseCap;

  /// Por qué no se pueden usar puntos; `null` si se puede.
  static RedeemBlock? redeemBlock(
    ClubBalance balance,
    DateTime now, {
    required ClubLevel level,
  }) {
    if (!balance.storeEnabled) return RedeemBlock.storeDisabled;
    if (level.number < minLevel) return RedeemBlock.level;
    final all =
        PointsRules.spendable(balance.lots, now) +
        PointsRules.byBrand(
          balance.lots,
          now,
        ).values.fold<int>(0, (a, v) => a + v);
    if (all < minRedeem) return RedeemBlock.minimum;
    return null;
  }

  /// Previsualización de una compra. Con [usePoints] se usan los de marca
  /// en sus productos y luego los generales, sin pasar los topes.
  static PointsQuote quote(
    List<CartLine> lines,
    ClubBalance balance,
    DateTime now, {
    required bool pro,
    required bool usePoints,
  }) {
    final level = LevelRules.of(balance.levelPoints);
    var subtotal = 0;
    var capMoney = 0;
    final brandCap = <String, int>{};
    for (final l in lines) {
      final price = unitPrice(l.product, pro: pro, level: level);
      final cap = unitCap(l.product, price) * l.quantity;
      subtotal += price * l.quantity;
      capMoney += cap;
      final b = l.product.brand;
      if (b != null) brandCap.update(b.id, (v) => v + cap, ifAbsent: () => cap);
    }
    final capPoints =
        math.min(capMoney, purchaseCap(pro: pro)) ~/ PriceConstants.pointValue;
    final blocked = redeemBlock(balance, now, level: level);
    if (!usePoints || blocked != null) {
      return PointsQuote(
        subtotal: subtotal,
        pointsCap: capPoints,
        pointsUsed: 0,
        blocked: blocked,
      );
    }
    var left = capPoints;
    var brandUsed = 0;
    final brands = PointsRules.byBrand(balance.lots, now);
    for (final e in brandCap.entries) {
      final take = math.min(
        math.min(brands[e.key] ?? 0, e.value ~/ PriceConstants.pointValue),
        left,
      );
      brandUsed += take;
      left -= take;
    }
    final general = math.min(PointsRules.spendable(balance.lots, now), left);
    return PointsQuote(
      subtotal: subtotal,
      pointsCap: capPoints,
      pointsUsed: general,
      brandPointsUsed: brandUsed,
    );
  }

  /// Lo que valen [points] en dinero.
  static int moneyOf(int points) => points * PriceConstants.pointValue;
}

/// Pedidos y devoluciones.
abstract final class OrderRules {
  /// Devoluciones hasta 5 días después de la entrega.
  static const returnDays = 5;

  /// Se tramitan en máximo 30 días.
  static const processDays = 30;

  /// Puntos reservados mientras se paga.
  static const reserve = Duration(minutes: 30);

  static DateTime? returnDeadline(Order o) {
    return o.deliveredAt?.add(const Duration(days: returnDays));
  }

  static bool canRequestReturn(Order o, DateTime now) {
    final end = returnDeadline(o);
    return o.status == OrderStatus.delivered &&
        end != null &&
        !now.isAfter(DateTime(end.year, end.month, end.day, 23, 59, 59));
  }

  /// Se puede pagar mientras los puntos sigan reservados.
  static bool canPay(Order o, DateTime now) =>
      o.status == OrderStatus.awaitingPayment &&
      (o.reservedUntil == null || now.isBefore(o.reservedUntil!));

  /// Cancelar antes de pagar devuelve la reserva (propuesto).
  static bool canCancel(Order o) =>
      o.status == OrderStatus.awaitingPayment ||
      o.status == OrderStatus.paymentRejected;

  /// Al devolver, los puntos vuelven a sus lotes con el vencimiento
  /// original; los de lotes que ya vencieron no vuelven (propuesto).
  static ({List<PointLot> lots, int lost}) restore(
    List<(PointLot, int)> consumed,
    DateTime now,
  ) {
    final lots = <PointLot>[];
    var lost = 0;
    for (final (lot, taken) in consumed) {
      if (now.isBefore(lot.expiresAt)) {
        lots.add(lot.withPoints(taken));
      } else {
        lost += taken;
      }
    }
    return (lots: lots, lost: lost);
  }
}

/// Por qué no se puede pedir un bono o una salida gratis.
enum PerkBlock { notPro, level, points, period, soldOut }

/// Bono de carrera y salida gratis (CLB-018 · CLB-019).
abstract final class PerkRules {
  /// Un bono cada 6 meses.
  static const bonusMonths = 6;

  /// Una salida gratis cada 3 meses.
  static const freeRideMonths = 3;

  /// Cuesta 10.000 puntos en nivel 3 y 20.000 en nivel 4 (propuesto).
  static int bonusCost(ClubLevel level) => level.number >= 4 ? 20000 : 10000;

  static PerkBlock? bonusBlock({
    required bool pro,
    required ClubBalance balance,
    required RaceBonusOffer offer,
    required DateTime now,
  }) {
    if (!pro) return PerkBlock.notPro;
    final level = LevelRules.of(balance.levelPoints);
    if (level.valueOf(BenefitKind.raceBonus) == null) return PerkBlock.level;
    final last = offer.lastIssued;
    if (last != null && now.isBefore(last.nextAvailableAt)) {
      return PerkBlock.period;
    }
    if (offer.soldOut) return PerkBlock.soldOut;
    if (balance.spendable < offer.cost) return PerkBlock.points;
    return null;
  }

  static DateTime nextBonusAt(DateTime issuedAt) =>
      addMonths(issuedAt, bonusMonths);

  static PerkBlock? freeRideBlock({
    required bool pro,
    required ClubLevel level,
    required FreeRide ride,
    required DateTime now,
  }) {
    if (!pro) return PerkBlock.notPro;
    if (level.valueOf(BenefitKind.freeRide) == null) return PerkBlock.level;
    final until = ride.availableUntil;
    if (ride.code != null || until == null || now.isAfter(until)) {
      return PerkBlock.period;
    }
    return null;
  }
}

/// «Puntos que dejaste de ganar» (CLB-014): solo retos mensuales en los que
/// estaba inscrito; los de marca no entran.
abstract final class MissedPointsRules {
  static int missed(MissedPointsMonth m) =>
      m.challenges.where((c) => !c.reached).fold(0, (a, c) => a + c.points);

  static int earned(MissedPointsMonth m) =>
      m.challenges.where((c) => c.reached).fold(0, (a, c) => a + c.points);

  static int missedCount(MissedPointsMonth m) =>
      m.challenges.where((c) => !c.reached).length;

  /// El cálculo de un mes sale el día 1 del siguiente.
  static DateTime readyOn(DateTime month) =>
      DateTime(month.year, month.month + 1);
}
