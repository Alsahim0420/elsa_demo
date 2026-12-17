import 'package:json_annotation/json_annotation.dart';

import '../../../../core/domain/person_ref.dart';
import '../../domain/entities/club_elsa.dart';
import '../../domain/entities/club_store.dart';

part 'club_elsa_models.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class BrandModel {
  const BrandModel({required this.id, required this.name});

  factory BrandModel.fromJson(Map<String, dynamic> json) =>
      _$BrandModelFromJson(json);

  final String id;
  final String name;

  Map<String, dynamic> toJson() => _$BrandModelToJson(this);

  Brand toEntity() => Brand(id: id, name: name);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class PointLotModel {
  const PointLotModel({
    required this.id,
    required this.points,
    required this.expiresAt,
    this.earned,
    this.brand,
    this.source = '',
  });

  factory PointLotModel.fromJson(Map<String, dynamic> json) =>
      _$PointLotModelFromJson(json);

  final String id;
  final int points;
  final int? earned;
  final DateTime expiresAt;
  final BrandModel? brand;
  final String source;

  Map<String, dynamic> toJson() => _$PointLotModelToJson(this);

  PointLot toEntity() => PointLot(
    id: id,
    points: points,
    earned: earned,
    expiresAt: expiresAt,
    brand: brand?.toEntity(),
    source: source,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubBalanceModel {
  const ClubBalanceModel({
    required this.spendable,
    required this.levelPoints,
    this.lots = const [],
    this.storeEnabled = true,
    this.updatedAt,
  });

  factory ClubBalanceModel.fromJson(Map<String, dynamic> json) =>
      _$ClubBalanceModelFromJson(json);

  final int spendable;
  final int levelPoints;
  final List<PointLotModel> lots;
  final bool storeEnabled;
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$ClubBalanceModelToJson(this);

  ClubBalance toEntity() => ClubBalance(
    spendable: spendable,
    levelPoints: levelPoints,
    lots: [for (final l in lots) l.toEntity()],
    storeEnabled: storeEnabled,
    updatedAt: updatedAt,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class PointMovementModel {
  const PointMovementModel({
    required this.id,
    required this.kind,
    required this.points,
    required this.title,
    required this.at,
    this.detail = '',
  });

  factory PointMovementModel.fromJson(Map<String, dynamic> json) =>
      _$PointMovementModelFromJson(json);

  final String id;
  @JsonKey(unknownEnumValue: MovementKind.adjusted)
  final MovementKind kind;
  final int points;
  final String title;
  final String detail;
  final DateTime at;

  Map<String, dynamic> toJson() => _$PointMovementModelToJson(this);

  PointMovement toEntity() => PointMovement(
    id: id,
    kind: kind,
    points: points,
    title: title,
    detail: detail,
    at: at,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class MovementPageModel {
  const MovementPageModel({this.items = const [], this.nextCursor});

  factory MovementPageModel.fromJson(Map<String, dynamic> json) =>
      _$MovementPageModelFromJson(json);

  final List<PointMovementModel> items;
  final String? nextCursor;

  Map<String, dynamic> toJson() => _$MovementPageModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RankingEntryModel {
  const RankingEntryModel({
    required this.position,
    required this.personId,
    required this.name,
    required this.level,
    required this.points,
    this.photoUrl,
    this.isMe = false,
  });

  factory RankingEntryModel.fromJson(Map<String, dynamic> json) =>
      _$RankingEntryModelFromJson(json);

  final int position;
  final String personId;
  final String name;
  final String? photoUrl;
  final int level;
  final int points;
  final bool isMe;

  Map<String, dynamic> toJson() => _$RankingEntryModelToJson(this);

  RankingEntry toEntity() => RankingEntry(
    position: position,
    person: PersonRef(id: personId, name: name, photoUrl: photoUrl),
    level: level,
    points: points,
    isMe: isMe,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RankingPageModel {
  const RankingPageModel({
    this.entries = const [],
    this.me,
    this.nextCursor,
    this.limited = false,
  });

  factory RankingPageModel.fromJson(Map<String, dynamic> json) =>
      _$RankingPageModelFromJson(json);

  final List<RankingEntryModel> entries;
  final RankingEntryModel? me;
  final String? nextCursor;
  final bool limited;

  Map<String, dynamic> toJson() => _$RankingPageModelToJson(this);

  RankingPage toEntity() => RankingPage(
    entries: [for (final e in entries) e.toEntity()],
    me: me?.toEntity(),
    nextCursor: nextCursor,
    limited: limited,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class MissedChallengeModel {
  const MissedChallengeModel({
    required this.title,
    required this.points,
    required this.reached,
    this.reachedAt,
    this.done = 0,
    this.target = 0,
    this.unit = MissedUnit.km,
  });

  factory MissedChallengeModel.fromJson(Map<String, dynamic> json) =>
      _$MissedChallengeModelFromJson(json);

  final String title;
  final int points;
  final bool reached;
  final DateTime? reachedAt;
  final double done;
  final double target;
  @JsonKey(unknownEnumValue: MissedUnit.km)
  final MissedUnit unit;

  Map<String, dynamic> toJson() => _$MissedChallengeModelToJson(this);

  MissedChallenge toEntity() => MissedChallenge(
    title: title,
    points: points,
    reached: reached,
    reachedAt: reachedAt,
    done: done,
    target: target,
    unit: unit,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class MissedPointsMonthModel {
  const MissedPointsMonthModel({
    required this.month,
    required this.closed,
    this.challenges = const [],
    this.readyOn,
  });

  factory MissedPointsMonthModel.fromJson(Map<String, dynamic> json) =>
      _$MissedPointsMonthModelFromJson(json);

  final DateTime month;
  final bool closed;
  final List<MissedChallengeModel> challenges;
  final DateTime? readyOn;

  Map<String, dynamic> toJson() => _$MissedPointsMonthModelToJson(this);

  MissedPointsMonth toEntity() => MissedPointsMonth(
    month: month,
    closed: closed,
    challenges: [for (final c in challenges) c.toEntity()],
    readyOn: readyOn,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class FreeRideModel {
  const FreeRideModel({this.availableUntil, this.nextAt, this.code});

  factory FreeRideModel.fromJson(Map<String, dynamic> json) =>
      _$FreeRideModelFromJson(json);

  final DateTime? availableUntil;
  final DateTime? nextAt;
  final String? code;

  Map<String, dynamic> toJson() => _$FreeRideModelToJson(this);

  FreeRide toEntity() =>
      FreeRide(availableUntil: availableUntil, nextAt: nextAt, code: code);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class BonusRaceModel {
  const BonusRaceModel({
    required this.id,
    required this.name,
    required this.date,
  });

  factory BonusRaceModel.fromJson(Map<String, dynamic> json) =>
      _$BonusRaceModelFromJson(json);

  final String id;
  final String name;
  final DateTime date;

  Map<String, dynamic> toJson() => _$BonusRaceModelToJson(this);

  BonusRace toEntity() => BonusRace(id: id, name: name, date: date);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class BonusCodeModel {
  const BonusCodeModel({
    required this.race,
    required this.code,
    required this.validUntil,
    required this.nextAvailableAt,
  });

  factory BonusCodeModel.fromJson(Map<String, dynamic> json) =>
      _$BonusCodeModelFromJson(json);

  final BonusRaceModel race;
  final String code;
  final DateTime validUntil;
  final DateTime nextAvailableAt;

  Map<String, dynamic> toJson() => _$BonusCodeModelToJson(this);

  BonusCode toEntity() => BonusCode(
    race: race.toEntity(),
    code: code,
    validUntil: validUntil,
    nextAvailableAt: nextAvailableAt,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class RaceBonusOfferModel {
  const RaceBonusOfferModel({
    required this.amount,
    required this.cost,
    this.races = const [],
    this.soldOut = false,
    this.nextQuotaAt,
    this.lastIssued,
  });

  factory RaceBonusOfferModel.fromJson(Map<String, dynamic> json) =>
      _$RaceBonusOfferModelFromJson(json);

  final int amount;
  final int cost;
  final List<BonusRaceModel> races;
  final bool soldOut;
  final DateTime? nextQuotaAt;
  final BonusCodeModel? lastIssued;

  Map<String, dynamic> toJson() => _$RaceBonusOfferModelToJson(this);

  RaceBonusOffer toEntity() => RaceBonusOffer(
    amount: amount,
    cost: cost,
    races: [for (final r in races) r.toEntity()],
    soldOut: soldOut,
    nextQuotaAt: nextQuotaAt,
    lastIssued: lastIssued?.toEntity(),
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ClubReferralModel {
  const ClubReferralModel({
    required this.name,
    required this.registeredAt,
    this.plan,
    this.points = 0,
    this.paidAt,
  });

  factory ClubReferralModel.fromJson(Map<String, dynamic> json) =>
      _$ClubReferralModelFromJson(json);

  final String name;
  final DateTime registeredAt;
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final ReferralPlan? plan;
  final int points;
  final DateTime? paidAt;

  Map<String, dynamic> toJson() => _$ClubReferralModelToJson(this);

  Referral toEntity() => Referral(
    name: name,
    registeredAt: registeredAt,
    plan: plan,
    points: points,
    paidAt: paidAt,
  );
}

/// Mis referidos y la tabla de puntos. El código sale de auth.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ReferralsModel {
  const ReferralsModel({this.rewards = const {}, this.referrals = const []});

  factory ReferralsModel.fromJson(Map<String, dynamic> json) =>
      _$ReferralsModelFromJson(json);

  final Map<ReferralPlan, int> rewards;
  final List<ClubReferralModel> referrals;

  Map<String, dynamic> toJson() => _$ReferralsModelToJson(this);

  ReferralInfo toEntity(String code) => ReferralInfo(
    code: code,
    rewards: rewards,
    referrals: [for (final r in referrals) r.toEntity()],
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.listPrice,
    required this.freemiumPrice,
    required this.proPrice,
    this.brand,
    this.description = '',
    this.margin,
    this.sizes = const [],
    this.stock = 1,
    this.physical = true,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  final String id;
  final String name;
  @JsonKey(unknownEnumValue: ProductCategory.allies)
  final ProductCategory category;
  final BrandModel? brand;
  final String description;
  final int listPrice;
  final int freemiumPrice;
  final int proPrice;
  final int? margin;
  final List<String> sizes;
  final int stock;
  final bool physical;

  Map<String, dynamic> toJson() => _$ProductModelToJson(this);

  Product toEntity() => Product(
    id: id,
    name: name,
    category: category,
    brand: brand?.toEntity(),
    description: description,
    listPrice: listPrice,
    freemiumPrice: freemiumPrice,
    proPrice: proPrice,
    margin: margin,
    sizes: sizes,
    stock: stock,
    physical: physical,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class CartLineModel {
  const CartLineModel({
    required this.id,
    required this.product,
    this.size,
    this.quantity = 1,
  });

  factory CartLineModel.fromJson(Map<String, dynamic> json) =>
      _$CartLineModelFromJson(json);

  final String id;
  final ProductModel product;
  final String? size;
  final int quantity;

  Map<String, dynamic> toJson() => _$CartLineModelToJson(this);

  CartLine toEntity() => CartLine(
    id: id,
    product: product.toEntity(),
    size: size,
    quantity: quantity,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class CartModel {
  const CartModel({this.lines = const []});

  factory CartModel.fromJson(Map<String, dynamic> json) =>
      _$CartModelFromJson(json);

  final List<CartLineModel> lines;

  Map<String, dynamic> toJson() => _$CartModelToJson(this);

  Cart toEntity() => Cart(lines: [for (final l in lines) l.toEntity()]);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class PointsQuoteModel {
  const PointsQuoteModel({
    required this.subtotal,
    required this.pointsCap,
    required this.pointsUsed,
    this.brandPointsUsed = 0,
    this.blocked,
  });

  factory PointsQuoteModel.fromJson(Map<String, dynamic> json) =>
      _$PointsQuoteModelFromJson(json);

  final int subtotal;
  final int pointsCap;
  final int pointsUsed;
  final int brandPointsUsed;
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final RedeemBlock? blocked;

  Map<String, dynamic> toJson() => _$PointsQuoteModelToJson(this);

  PointsQuote toEntity() => PointsQuote(
    subtotal: subtotal,
    pointsCap: pointsCap,
    pointsUsed: pointsUsed,
    brandPointsUsed: brandPointsUsed,
    blocked: blocked,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class OrderLineModel {
  const OrderLineModel({
    required this.name,
    required this.listPrice,
    required this.price,
    this.size,
    this.brand,
    this.discountPercent = 0,
  });

  factory OrderLineModel.fromJson(Map<String, dynamic> json) =>
      _$OrderLineModelFromJson(json);

  final String name;
  final String? size;
  final BrandModel? brand;
  final int listPrice;
  final int price;
  final int discountPercent;

  Map<String, dynamic> toJson() => _$OrderLineModelToJson(this);

  OrderLine toEntity() => OrderLine(
    name: name,
    size: size,
    brand: brand?.toEntity(),
    listPrice: listPrice,
    price: price,
    discountPercent: discountPercent,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class OrderModel {
  const OrderModel({
    required this.id,
    required this.number,
    required this.lines,
    required this.status,
    required this.createdAt,
    required this.subtotal,
    this.pointsUsed = 0,
    this.money = 0,
    this.reference,
    this.reservedUntil,
    this.paidAt,
    this.shippedAt,
    this.carrier,
    this.tracking,
    this.estimatedAt,
    this.deliveredAt,
    this.returnReason,
    this.returnRequestedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  final String id;
  final String number;
  final List<OrderLineModel> lines;
  @JsonKey(unknownEnumValue: OrderStatus.paymentPending)
  final OrderStatus status;
  final DateTime createdAt;
  final int subtotal;
  final int pointsUsed;
  final int money;
  final String? reference;
  final DateTime? reservedUntil;
  final DateTime? paidAt;
  final DateTime? shippedAt;
  final String? carrier;
  final String? tracking;
  final DateTime? estimatedAt;
  final DateTime? deliveredAt;
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final ReturnReason? returnReason;
  final DateTime? returnRequestedAt;

  Map<String, dynamic> toJson() => _$OrderModelToJson(this);

  OrderModel copyWith({
    OrderStatus? status,
    DateTime? paidAt,
    ReturnReason? returnReason,
    DateTime? returnRequestedAt,
  }) => OrderModel.fromJson({
    ...toJson(),
    'status': _$OrderStatusEnumMap[status ?? this.status],
    if (paidAt != null) 'paid_at': paidAt.toIso8601String(),
    if (returnReason != null)
      'return_reason': _$ReturnReasonEnumMap[returnReason],
    if (returnRequestedAt != null)
      'return_requested_at': returnRequestedAt.toIso8601String(),
  });

  Order toEntity() => Order(
    id: id,
    number: number,
    lines: [for (final l in lines) l.toEntity()],
    status: status,
    createdAt: createdAt,
    subtotal: subtotal,
    pointsUsed: pointsUsed,
    money: money,
    reference: reference,
    reservedUntil: reservedUntil,
    paidAt: paidAt,
    shippedAt: shippedAt,
    carrier: carrier,
    tracking: tracking,
    estimatedAt: estimatedAt,
    deliveredAt: deliveredAt,
    returnReason: returnReason,
    returnRequestedAt: returnRequestedAt,
  );
}
