import 'package:app_elsa_360/features/club_elsa/domain/entities/club_elsa.dart';
import 'package:app_elsa_360/features/club_elsa/domain/entities/club_store.dart';
import 'package:app_elsa_360/features/club_elsa/domain/services/club_elsa_rules.dart';
import 'package:app_elsa_360/features/club_elsa/domain/validators/club_elsa_validators.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reglas puras del Club ELSA con un reloj fijo.
void main() {
  final now = DateTime(2026, 12, 10, 9);
  DateTime inDays(int d) =>
      DateTime(now.year, now.month, now.day).add(Duration(days: d));
  const ib = Brand(id: 'b-ib', name: 'IB Sports');

  // Igual que el simulador: 8.500 para gastar y 450 de IB Sports.
  final lots = [
    PointLot(id: 'l-1', points: 150, expiresAt: inDays(7)),
    PointLot(id: 'l-2', points: 650, expiresAt: inDays(26)),
    PointLot(id: 'l-3', points: 1200, expiresAt: inDays(300)),
    PointLot(id: 'l-4', points: 6500, expiresAt: inDays(520)),
    PointLot(id: 'l-ib', points: 450, expiresAt: inDays(355), brand: ib),
    PointLot(id: 'l-old', points: 120, expiresAt: inDays(-1)),
  ];
  final balance = ClubBalance(
    spendable: 8500,
    levelPoints: 1500,
    lots: lots,
    storeEnabled: true,
    updatedAt: now,
  );

  const jersey = Product(
    id: 'p-jersey',
    name: 'Jersey ELSA 2026',
    category: ProductCategory.jersey,
    listPrice: 189000,
    freemiumPrice: 189000,
    proPrice: 170100,
    margin: 75600,
    sizes: ['S', 'M', 'L'],
  );
  const cap = Product(
    id: 'p-gorra',
    name: 'Gorra IB Sports Trail',
    category: ProductCategory.allies,
    listPrice: 90000,
    freemiumPrice: 81000,
    proPrice: 76500,
    brand: ib,
  );

  group('PointsRules', () {
    test('saldo para gastar: sin marcas ni vencidos', () {
      expect(PointsRules.spendable(lots, now), 8500);
      expect(PointsRules.byBrand(lots, now), {'b-ib': 450});
    });

    test('por vencer: los de los próximos 7 días, el que vence antes '
        'primero', () {
      expect(PointsRules.expiringSoon(lots, now), 150);
      expect(PointsRules.expiring(lots, now).first.id, 'l-1');
      expect(PointsRules.daysLeft(lots.first, now), 7);
    });

    test('se consume primero la marca y luego el lote que vence antes', () {
      final c = PointsRules.consume(lots, 700, now, brandId: 'b-ib')!;
      expect(
        [for (final (l, n) in c) '${l.id}:$n'],
        ['l-ib:450', 'l-1:150', 'l-2:100'],
      );
      expect(PointsRules.consume(lots, 9000, now), isNull);
    });

    test('vencen a los 18 meses (marcas a los 12)', () {
      expect(
        PointsRules.expiryOf(DateTime(2026, 8, 31)),
        DateTime(2028, 2, 29),
      );
      expect(
        PointsRules.expiryOf(DateTime(2026, 12, 10), brand: true),
        DateTime(2027, 12, 10),
      );
    });
  });

  group('LevelRules', () {
    test('niveles por puntos de nivel', () {
      expect(LevelRules.of(0).number, 1);
      expect(LevelRules.of(999).number, 1);
      expect(LevelRules.of(1000).number, 2);
      expect(LevelRules.of(12400).number, 3);
      expect(LevelRules.of(25000).number, 4);
    });

    test('avance: «Te faltan 8.500 puntos para el nivel 3»', () {
      final p = LevelRules.progress(1500);
      expect(p.level.number, 2);
      expect(p.next!.number, 3);
      expect(p.missing, 8500);
      expect(p.fraction, closeTo(500 / 9000, .0001));
      expect(LevelRules.progress(25000).isMax, isTrue);
    });

    test('en el nivel 1 se muestran los beneficios del 2', () {
      expect(LevelRules.shownBenefits(200).number, 2);
      expect(LevelRules.shownBenefits(1500).number, 2);
    });
  });

  group('PriceRules', () {
    final level2 = LevelRules.of(1500);

    test('precio por plan y nivel; tope del 40 % o el margen', () {
      expect(PriceRules.unitPrice(jersey, pro: true, level: level2), 170100);
      expect(PriceRules.unitPrice(jersey, pro: false, level: level2), 189000);
      expect(PriceRules.unitPrice(cap, pro: true, level: level2), 76500);
      expect(PriceRules.unitCap(jersey, 170100), 68040);
      // Con un margen menor, manda el margen.
      expect(
        PriceRules.unitCap(
          const Product(
            id: 'x',
            name: 'x',
            category: ProductCategory.jersey,
            listPrice: 100000,
            freemiumPrice: 100000,
            proPrice: 100000,
            margin: 10000,
          ),
          100000,
        ),
        10000,
      );
    });

    test('«Usar mis puntos»: 6.804 puntos y se pagan \$ 102.060', () {
      const lines = [CartLine(id: 'c1', product: jersey, size: 'L')];
      final q = PriceRules.quote(
        lines,
        balance,
        now,
        pro: true,
        usePoints: true,
      );
      expect(q.subtotal, 170100);
      expect(q.pointsCap, 6804);
      expect(q.pointsUsed, 6804);
      expect(q.money, 102060);
      final off = PriceRules.quote(
        lines,
        balance,
        now,
        pro: true,
        usePoints: false,
      );
      expect(off.money, 170100);
    });

    test('Freemium: canje hasta \$ 20.000 por compra', () {
      const lines = [CartLine(id: 'c1', product: jersey, size: 'L')];
      final q = PriceRules.quote(
        lines,
        balance,
        now,
        pro: false,
        usePoints: true,
      );
      expect(q.pointsUsed, 2000);
      expect(q.money, 189000 - 20000);
    });

    test('en productos de marca se usan primero los puntos de la marca', () {
      const lines = [CartLine(id: 'c1', product: cap)];
      final q = PriceRules.quote(
        lines,
        balance,
        now,
        pro: true,
        usePoints: true,
      );
      expect(q.brandPointsUsed, 450);
      expect(q.pointsUsed, 3060 - 450);
      expect(q.money, 76500 - 30600);
    });

    test('no se canjea en nivel 1, con menos de 1.000 o sin tienda', () {
      expect(
        PriceRules.redeemBlock(
          ClubBalance(
            spendable: 200,
            levelPoints: 200,
            lots: [PointLot(id: 'a', points: 200, expiresAt: inDays(90))],
            storeEnabled: true,
            updatedAt: now,
          ),
          now,
          level: LevelRules.of(200),
        ),
        RedeemBlock.level,
      );
      expect(
        PriceRules.redeemBlock(
          ClubBalance(
            spendable: 900,
            levelPoints: 1500,
            lots: [PointLot(id: 'a', points: 900, expiresAt: inDays(90))],
            storeEnabled: true,
            updatedAt: now,
          ),
          now,
          level: level2,
        ),
        RedeemBlock.minimum,
      );
      expect(
        PriceRules.redeemBlock(
          ClubBalance(
            spendable: 8500,
            levelPoints: 1500,
            lots: lots,
            storeEnabled: false,
            updatedAt: now,
          ),
          now,
          level: level2,
        ),
        RedeemBlock.storeDisabled,
      );
      expect(PriceRules.redeemBlock(balance, now, level: level2), isNull);
    });
  });

  group('OrderRules', () {
    Order order(OrderStatus status, {DateTime? deliveredAt, DateTime? until}) =>
        Order(
          id: 'o',
          number: '1',
          lines: const [],
          status: status,
          createdAt: now,
          subtotal: 1000,
          pointsUsed: 0,
          money: 1000,
          deliveredAt: deliveredAt,
          reservedUntil: until,
        );

    test('devolución hasta 5 días después de recibirlo', () {
      expect(
        OrderRules.canRequestReturn(
          order(OrderStatus.delivered, deliveredAt: inDays(-2)),
          now,
        ),
        isTrue,
      );
      expect(
        OrderRules.canRequestReturn(
          order(OrderStatus.delivered, deliveredAt: inDays(-6)),
          now,
        ),
        isFalse,
      );
      expect(
        OrderRules.canRequestReturn(order(OrderStatus.shipped), now),
        isFalse,
      );
    });

    test('pagar mientras los puntos estén reservados; cancelar sin pagar', () {
      final waiting = order(
        OrderStatus.awaitingPayment,
        until: now.add(const Duration(minutes: 10)),
      );
      expect(OrderRules.canPay(waiting, now), isTrue);
      expect(
        OrderRules.canPay(waiting, now.add(const Duration(minutes: 31))),
        isFalse,
      );
      expect(OrderRules.canCancel(waiting), isTrue);
      expect(OrderRules.canCancel(order(OrderStatus.paid)), isFalse);
    });

    test('al devolver, los puntos vuelven a su lote salvo los vencidos', () {
      final r = OrderRules.restore([(lots[0], 100), (lots[5], 50)], now);
      expect(r.lots.single.id, 'l-1');
      expect(r.lots.single.points, 100);
      expect(r.lost, 50);
    });
  });

  group('PerkRules', () {
    RaceBonusOffer offer({bool soldOut = false, BonusCode? last}) =>
        RaceBonusOffer(
          amount: 100000,
          cost: 10000,
          races: const [],
          soldOut: soldOut,
          lastIssued: last,
        );
    ClubBalance at(int levelPoints, int spendable) => ClubBalance(
      spendable: spendable,
      levelPoints: levelPoints,
      lots: const [],
      storeEnabled: true,
      updatedAt: now,
    );

    test('bono de carrera: Pro, nivel 3, puntos, una vez cada 6 meses y '
        'con cupo', () {
      expect(PerkRules.bonusCost(LevelRules.of(25000)), 20000);
      expect(PerkRules.bonusCost(LevelRules.of(12400)), 10000);
      expect(
        PerkRules.bonusBlock(
          pro: false,
          balance: at(12400, 12400),
          offer: offer(),
          now: now,
        ),
        PerkBlock.notPro,
      );
      expect(
        PerkRules.bonusBlock(
          pro: true,
          balance: at(1500, 8500),
          offer: offer(),
          now: now,
        ),
        PerkBlock.level,
      );
      expect(
        PerkRules.bonusBlock(
          pro: true,
          balance: at(12400, 900),
          offer: offer(),
          now: now,
        ),
        PerkBlock.points,
      );
      expect(
        PerkRules.bonusBlock(
          pro: true,
          balance: at(12400, 12400),
          offer: offer(soldOut: true),
          now: now,
        ),
        PerkBlock.soldOut,
      );
      final issued = BonusCode(
        race: BonusRace(id: 'r', name: 'r', date: now),
        code: 'X',
        validUntil: inDays(30),
        nextAvailableAt: PerkRules.nextBonusAt(now),
      );
      expect(
        PerkRules.bonusBlock(
          pro: true,
          balance: at(12400, 12400),
          offer: offer(last: issued),
          now: now,
        ),
        PerkBlock.period,
      );
      expect(PerkRules.nextBonusAt(now), DateTime(2027, 6, 10, 9));
    });

    test('salida gratis: Pro, desde el nivel 2 y una por periodo', () {
      final ride = FreeRide(availableUntil: inDays(80));
      expect(
        PerkRules.freeRideBlock(
          pro: true,
          level: LevelRules.of(1500),
          ride: ride,
          now: now,
        ),
        isNull,
      );
      expect(
        PerkRules.freeRideBlock(
          pro: true,
          level: LevelRules.of(200),
          ride: ride,
          now: now,
        ),
        PerkBlock.level,
      );
      expect(
        PerkRules.freeRideBlock(
          pro: true,
          level: LevelRules.of(1500),
          ride: const FreeRide(code: 'SALIDA-1'),
          now: now,
        ),
        PerkBlock.period,
      );
    });
  });

  test('puntos que dejaste de ganar: el total sale de las filas', () {
    final m = MissedPointsMonth(
      month: DateTime(2026, 11),
      closed: true,
      challenges: const [
        MissedChallenge(title: 'a', points: 200, reached: false),
        MissedChallenge(title: 'b', points: 15, reached: true),
        MissedChallenge(title: 'c', points: 80, reached: false),
      ],
    );
    expect(MissedPointsRules.missed(m), 280);
    expect(MissedPointsRules.earned(m), 15);
    expect(MissedPointsRules.missedCount(m), 2);
    expect(MissedPointsRules.readyOn(DateTime(2026, 12)), DateTime(2027));
  });

  group('ClubElsaValidators', () {
    test('talla obligatoria si el producto tiene tallas', () {
      expect(
        ClubElsaValidators.size(jersey, null),
        ClubFieldError.sizeRequired,
      );
      expect(
        ClubElsaValidators.size(jersey, 'XXXL'),
        ClubFieldError.sizeRequired,
      );
      expect(ClubElsaValidators.size(jersey, 'M'), isNull);
      expect(ClubElsaValidators.size(cap, null), isNull);
    });

    test('devolución: motivo y, con «Otro motivo», el detalle', () {
      expect(ClubElsaValidators.reason(null), ClubFieldError.reasonRequired);
      expect(ClubElsaValidators.reason(ReturnReason.defective), isNull);
      expect(
        ClubElsaValidators.detail(ReturnReason.other, '  '),
        ClubFieldError.detailRequired,
      );
      expect(
        ClubElsaValidators.detail(ReturnReason.defective, 'x' * 281),
        ClubFieldError.detailTooLong,
      );
      expect(ClubElsaValidators.detail(ReturnReason.defective, ''), isNull);
    });
  });
}
