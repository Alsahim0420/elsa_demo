import '../../../../core/domain/person_ref.dart';

/// Marca aliada que paga retos de marca y vende en la tienda.
class Brand {
  const Brand({required this.id, required this.name});

  final String id;
  final String name;
}

/// Lote de puntos para gastar. Vence en [expiresAt]; se consume primero el
/// que vence antes. Con [brand], son puntos de un reto de marca: solo se
/// gastan en sus productos y no cuentan para el nivel.
class PointLot {
  const PointLot({
    required this.id,
    required this.points,
    required this.expiresAt,
    this.earned,
    this.brand,
    this.source = '',
  });

  final String id;

  /// Lo que queda del lote.
  final int points;

  /// Lo que se ganó (si ya se gastó una parte).
  final int? earned;
  final DateTime expiresAt;
  final Brand? brand;

  /// «Reto Trail IB Sports».
  final String source;

  bool get isBrand => brand != null;

  PointLot withPoints(int value) => PointLot(
    id: id,
    points: value,
    expiresAt: expiresAt,
    earned: earned ?? points,
    brand: brand,
    source: source,
  );
}

/// Saldo de una marca (CLB-012 · Saldos por marca).
class BrandBalance {
  const BrandBalance({
    required this.brand,
    required this.points,
    required this.source,
    required this.expiresAt,
  });

  final Brand brand;
  final int points;
  final String source;

  /// El vencimiento más próximo.
  final DateTime expiresAt;
}

/// Lo que el servidor dice que tengo. La app nunca lo calcula por su cuenta:
/// las reglas puras solo explican y previsualizan.
class ClubBalance {
  const ClubBalance({
    required this.spendable,
    required this.levelPoints,
    this.lots = const [],
    this.storeEnabled = true,
    this.updatedAt,
  });

  static const empty = ClubBalance(spendable: 0, levelPoints: 0);

  /// Puntos para gastar (generales, sin los de marca).
  final int spendable;

  /// Puntos de nivel: no bajan al canjear.
  final int levelPoints;

  /// Lotes vigentes, generales y de marca.
  final List<PointLot> lots;

  /// La tienda está abierta (`club.store_enabled`).
  final bool storeEnabled;
  final DateTime? updatedAt;

  bool get isEmpty => spendable == 0 && levelPoints == 0 && lots.isEmpty;
}

/// Tipo de movimiento (filtros de CLB-012).
enum MovementKind { earned, redeemed, returned, adjusted, expired }

/// Filtro del historial: Todos, Ganados, Canjeados.
enum MovementFilter { all, earned, redeemed }

class PointMovement {
  const PointMovement({
    required this.id,
    required this.kind,
    required this.points,
    required this.title,
    required this.at,
    this.detail = '',
  });

  final String id;
  final MovementKind kind;

  /// Con signo: + ganados, devueltos o ajustes a favor; − canjes y vencidos.
  final int points;

  /// «Reto Correr 100 km».
  final String title;

  /// «Asistencia con QR».
  final String detail;
  final DateTime at;
}

/// Beneficio de un nivel (CLB-011 · CLB-019).
enum BenefitKind {
  /// [LevelBenefit.value] chats al día con el coach.
  coachChats,

  /// Salida gratis con ELSA cada 3 meses.
  freeRide,

  /// [LevelBenefit.value] % en productos ELSA.
  levelDiscount,

  /// Canjear puntos en la tienda.
  redeem,

  /// Bono de carrera de $[LevelBenefit.value].
  raceBonus,

  /// Informe completo semanal (pronto).
  weeklyReport,
}

class LevelBenefit {
  const LevelBenefit(this.kind, [this.value = 0]);

  final BenefitKind kind;
  final int value;
}

/// Un nivel del Club: desde [from] puntos de nivel.
class ClubLevel {
  const ClubLevel({
    required this.number,
    required this.from,
    required this.benefits,
  });

  final int number;
  final int from;
  final List<LevelBenefit> benefits;

  int? valueOf(BenefitKind kind) {
    for (final b in benefits) {
      if (b.kind == kind) return b.value;
    }
    return null;
  }
}

/// Dónde está la persona en los niveles.
class LevelProgress {
  const LevelProgress({
    required this.level,
    required this.next,
    required this.fraction,
    required this.missing,
  });

  final ClubLevel level;

  /// `null` en el nivel máximo.
  final ClubLevel? next;

  /// 0 a 1 hacia [next].
  final double fraction;

  /// Puntos de nivel que faltan para [next].
  final int missing;

  bool get isMax => next == null;
}

/// Fila del ranking del Club (por puntos de nivel).
class RankingEntry {
  const RankingEntry({
    required this.position,
    required this.person,
    required this.level,
    required this.points,
    this.isMe = false,
  });

  final int position;
  final PersonRef person;
  final int level;
  final int points;
  final bool isMe;
}

class RankingPage {
  const RankingPage({
    this.entries = const [],
    this.me,
    this.nextCursor,
    this.limited = false,
  });

  final List<RankingEntry> entries;

  /// `null`: no se pudo cargar mi posición (o aún no tengo puntos).
  final RankingEntry? me;
  final String? nextCursor;

  /// Freemium: solo los primeros y mi fila (CLB-013).
  final bool limited;
}

/// Un reto mensual en el cálculo de «Puntos que dejaste de ganar».
class MissedChallenge {
  const MissedChallenge({
    required this.title,
    required this.points,
    required this.reached,
    this.reachedAt,
    this.done = 0,
    this.target = 0,
    this.unit = MissedUnit.km,
  });

  final String title;

  /// Los puntos del reto (los que se ganaron o se dejaron de ganar).
  final int points;
  final bool reached;
  final DateTime? reachedAt;
  final double done;
  final double target;
  final MissedUnit unit;
}

enum MissedUnit { km, activities, percent }

/// Cierre de un mes (CLB-014). Sin [closed], el cálculo estará el
/// [readyOn].
class MissedPointsMonth {
  const MissedPointsMonth({
    required this.month,
    required this.closed,
    this.challenges = const [],
    this.readyOn,
  });

  final DateTime month;
  final bool closed;
  final List<MissedChallenge> challenges;
  final DateTime? readyOn;
}

/// Salida gratis con ELSA (CLB-019), cada 3 meses.
class FreeRide {
  const FreeRide({this.availableUntil, this.nextAt, this.code});

  /// Se puede reclamar hasta esta fecha.
  final DateTime? availableUntil;

  /// La próxima, si ya se usó la de este periodo.
  final DateTime? nextAt;

  /// Código de inscripción ya reclamado.
  final String? code;
}

/// Carrera aliada para el bono.
class BonusRace {
  const BonusRace({required this.id, required this.name, required this.date});

  final String id;
  final String name;
  final DateTime date;
}

/// Código del bono emitido (CLB-018).
class BonusCode {
  const BonusCode({
    required this.race,
    required this.code,
    required this.validUntil,
    required this.nextAvailableAt,
  });

  final BonusRace race;
  final String code;
  final DateTime validUntil;
  final DateTime nextAvailableAt;
}

/// Lo que ofrece el bono ahora.
class RaceBonusOffer {
  const RaceBonusOffer({
    required this.amount,
    required this.cost,
    required this.races,
    this.soldOut = false,
    this.nextQuotaAt,
    this.lastIssued,
  });

  final int amount;
  final int cost;
  final List<BonusRace> races;

  /// Se acabaron los cupos del mes (presupuesto de ELSA).
  final bool soldOut;
  final DateTime? nextQuotaAt;

  /// El último código emitido (cuenta para el periodo de 6 meses).
  final BonusCode? lastIssued;
}

/// Plan que pagó un amigo referido.
enum ReferralPlan { monthly, quarterly, semiannual, annual }

class Referral {
  const Referral({
    required this.name,
    required this.registeredAt,
    this.plan,
    this.points = 0,
    this.paidAt,
  });

  final String name;
  final DateTime registeredAt;
  final ReferralPlan? plan;
  final int points;

  /// `null`: se registró, aún no paga Pro.
  final DateTime? paidAt;

  bool get paid => paidAt != null;
}

/// Mi código y lo que da cada plan (CLB-022).
class ReferralInfo {
  const ReferralInfo({
    required this.code,
    required this.rewards,
    this.referrals = const [],
  });

  final String code;
  final Map<ReferralPlan, int> rewards;
  final List<Referral> referrals;

  String get link => 'elsa360.com/r/$code';

  int get earned => referrals.fold(0, (a, r) => a + (r.paid ? r.points : 0));
  int get paidCount => referrals.where((r) => r.paid).length;
}
