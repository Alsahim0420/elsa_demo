// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'club_elsa_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandModel _$BrandModelFromJson(Map<String, dynamic> json) =>
    BrandModel(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$BrandModelToJson(BrandModel instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

PointLotModel _$PointLotModelFromJson(Map<String, dynamic> json) =>
    PointLotModel(
      id: json['id'] as String,
      points: (json['points'] as num).toInt(),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      earned: (json['earned'] as num?)?.toInt(),
      brand: json['brand'] == null
          ? null
          : BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
      source: json['source'] as String? ?? '',
    );

Map<String, dynamic> _$PointLotModelToJson(PointLotModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'points': instance.points,
      'earned': instance.earned,
      'expires_at': instance.expiresAt.toIso8601String(),
      'brand': instance.brand?.toJson(),
      'source': instance.source,
    };

ClubBalanceModel _$ClubBalanceModelFromJson(Map<String, dynamic> json) =>
    ClubBalanceModel(
      spendable: (json['spendable'] as num).toInt(),
      levelPoints: (json['level_points'] as num).toInt(),
      lots:
          (json['lots'] as List<dynamic>?)
              ?.map((e) => PointLotModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      storeEnabled: json['store_enabled'] as bool? ?? true,
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$ClubBalanceModelToJson(ClubBalanceModel instance) =>
    <String, dynamic>{
      'spendable': instance.spendable,
      'level_points': instance.levelPoints,
      'lots': instance.lots.map((e) => e.toJson()).toList(),
      'store_enabled': instance.storeEnabled,
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

PointMovementModel _$PointMovementModelFromJson(Map<String, dynamic> json) =>
    PointMovementModel(
      id: json['id'] as String,
      kind: $enumDecode(
        _$MovementKindEnumMap,
        json['kind'],
        unknownValue: MovementKind.adjusted,
      ),
      points: (json['points'] as num).toInt(),
      title: json['title'] as String,
      at: DateTime.parse(json['at'] as String),
      detail: json['detail'] as String? ?? '',
    );

Map<String, dynamic> _$PointMovementModelToJson(PointMovementModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$MovementKindEnumMap[instance.kind]!,
      'points': instance.points,
      'title': instance.title,
      'detail': instance.detail,
      'at': instance.at.toIso8601String(),
    };

const _$MovementKindEnumMap = {
  MovementKind.earned: 'earned',
  MovementKind.redeemed: 'redeemed',
  MovementKind.returned: 'returned',
  MovementKind.adjusted: 'adjusted',
  MovementKind.expired: 'expired',
};

MovementPageModel _$MovementPageModelFromJson(Map<String, dynamic> json) =>
    MovementPageModel(
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (e) => PointMovementModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      nextCursor: json['next_cursor'] as String?,
    );

Map<String, dynamic> _$MovementPageModelToJson(MovementPageModel instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'next_cursor': instance.nextCursor,
    };

RankingEntryModel _$RankingEntryModelFromJson(Map<String, dynamic> json) =>
    RankingEntryModel(
      position: (json['position'] as num).toInt(),
      personId: json['person_id'] as String,
      name: json['name'] as String,
      level: (json['level'] as num).toInt(),
      points: (json['points'] as num).toInt(),
      photoUrl: json['photo_url'] as String?,
      isMe: json['is_me'] as bool? ?? false,
    );

Map<String, dynamic> _$RankingEntryModelToJson(RankingEntryModel instance) =>
    <String, dynamic>{
      'position': instance.position,
      'person_id': instance.personId,
      'name': instance.name,
      'photo_url': instance.photoUrl,
      'level': instance.level,
      'points': instance.points,
      'is_me': instance.isMe,
    };

RankingPageModel _$RankingPageModelFromJson(Map<String, dynamic> json) =>
    RankingPageModel(
      entries:
          (json['entries'] as List<dynamic>?)
              ?.map(
                (e) => RankingEntryModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      me: json['me'] == null
          ? null
          : RankingEntryModel.fromJson(json['me'] as Map<String, dynamic>),
      nextCursor: json['next_cursor'] as String?,
      limited: json['limited'] as bool? ?? false,
    );

Map<String, dynamic> _$RankingPageModelToJson(RankingPageModel instance) =>
    <String, dynamic>{
      'entries': instance.entries.map((e) => e.toJson()).toList(),
      'me': instance.me?.toJson(),
      'next_cursor': instance.nextCursor,
      'limited': instance.limited,
    };

MissedChallengeModel _$MissedChallengeModelFromJson(
  Map<String, dynamic> json,
) => MissedChallengeModel(
  title: json['title'] as String,
  points: (json['points'] as num).toInt(),
  reached: json['reached'] as bool,
  reachedAt: json['reached_at'] == null
      ? null
      : DateTime.parse(json['reached_at'] as String),
  done: (json['done'] as num?)?.toDouble() ?? 0,
  target: (json['target'] as num?)?.toDouble() ?? 0,
  unit:
      $enumDecodeNullable(
        _$MissedUnitEnumMap,
        json['unit'],
        unknownValue: MissedUnit.km,
      ) ??
      MissedUnit.km,
);

Map<String, dynamic> _$MissedChallengeModelToJson(
  MissedChallengeModel instance,
) => <String, dynamic>{
  'title': instance.title,
  'points': instance.points,
  'reached': instance.reached,
  'reached_at': instance.reachedAt?.toIso8601String(),
  'done': instance.done,
  'target': instance.target,
  'unit': _$MissedUnitEnumMap[instance.unit]!,
};

const _$MissedUnitEnumMap = {
  MissedUnit.km: 'km',
  MissedUnit.activities: 'activities',
  MissedUnit.percent: 'percent',
};

MissedPointsMonthModel _$MissedPointsMonthModelFromJson(
  Map<String, dynamic> json,
) => MissedPointsMonthModel(
  month: DateTime.parse(json['month'] as String),
  closed: json['closed'] as bool,
  challenges:
      (json['challenges'] as List<dynamic>?)
          ?.map((e) => MissedChallengeModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  readyOn: json['ready_on'] == null
      ? null
      : DateTime.parse(json['ready_on'] as String),
);

Map<String, dynamic> _$MissedPointsMonthModelToJson(
  MissedPointsMonthModel instance,
) => <String, dynamic>{
  'month': instance.month.toIso8601String(),
  'closed': instance.closed,
  'challenges': instance.challenges.map((e) => e.toJson()).toList(),
  'ready_on': instance.readyOn?.toIso8601String(),
};

FreeRideModel _$FreeRideModelFromJson(Map<String, dynamic> json) =>
    FreeRideModel(
      availableUntil: json['available_until'] == null
          ? null
          : DateTime.parse(json['available_until'] as String),
      nextAt: json['next_at'] == null
          ? null
          : DateTime.parse(json['next_at'] as String),
      code: json['code'] as String?,
    );

Map<String, dynamic> _$FreeRideModelToJson(FreeRideModel instance) =>
    <String, dynamic>{
      'available_until': instance.availableUntil?.toIso8601String(),
      'next_at': instance.nextAt?.toIso8601String(),
      'code': instance.code,
    };

BonusRaceModel _$BonusRaceModelFromJson(Map<String, dynamic> json) =>
    BonusRaceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      date: DateTime.parse(json['date'] as String),
    );

Map<String, dynamic> _$BonusRaceModelToJson(BonusRaceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'date': instance.date.toIso8601String(),
    };

BonusCodeModel _$BonusCodeModelFromJson(Map<String, dynamic> json) =>
    BonusCodeModel(
      race: BonusRaceModel.fromJson(json['race'] as Map<String, dynamic>),
      code: json['code'] as String,
      validUntil: DateTime.parse(json['valid_until'] as String),
      nextAvailableAt: DateTime.parse(json['next_available_at'] as String),
    );

Map<String, dynamic> _$BonusCodeModelToJson(BonusCodeModel instance) =>
    <String, dynamic>{
      'race': instance.race.toJson(),
      'code': instance.code,
      'valid_until': instance.validUntil.toIso8601String(),
      'next_available_at': instance.nextAvailableAt.toIso8601String(),
    };

RaceBonusOfferModel _$RaceBonusOfferModelFromJson(Map<String, dynamic> json) =>
    RaceBonusOfferModel(
      amount: (json['amount'] as num).toInt(),
      cost: (json['cost'] as num).toInt(),
      races:
          (json['races'] as List<dynamic>?)
              ?.map((e) => BonusRaceModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      soldOut: json['sold_out'] as bool? ?? false,
      nextQuotaAt: json['next_quota_at'] == null
          ? null
          : DateTime.parse(json['next_quota_at'] as String),
      lastIssued: json['last_issued'] == null
          ? null
          : BonusCodeModel.fromJson(
              json['last_issued'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$RaceBonusOfferModelToJson(
  RaceBonusOfferModel instance,
) => <String, dynamic>{
  'amount': instance.amount,
  'cost': instance.cost,
  'races': instance.races.map((e) => e.toJson()).toList(),
  'sold_out': instance.soldOut,
  'next_quota_at': instance.nextQuotaAt?.toIso8601String(),
  'last_issued': instance.lastIssued?.toJson(),
};

ClubReferralModel _$ClubReferralModelFromJson(Map<String, dynamic> json) =>
    ClubReferralModel(
      name: json['name'] as String,
      registeredAt: DateTime.parse(json['registered_at'] as String),
      plan: $enumDecodeNullable(
        _$ReferralPlanEnumMap,
        json['plan'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
      points: (json['points'] as num?)?.toInt() ?? 0,
      paidAt: json['paid_at'] == null
          ? null
          : DateTime.parse(json['paid_at'] as String),
    );

Map<String, dynamic> _$ClubReferralModelToJson(ClubReferralModel instance) =>
    <String, dynamic>{
      'name': instance.name,
      'registered_at': instance.registeredAt.toIso8601String(),
      'plan': _$ReferralPlanEnumMap[instance.plan],
      'points': instance.points,
      'paid_at': instance.paidAt?.toIso8601String(),
    };

const _$ReferralPlanEnumMap = {
  ReferralPlan.monthly: 'monthly',
  ReferralPlan.quarterly: 'quarterly',
  ReferralPlan.semiannual: 'semiannual',
  ReferralPlan.annual: 'annual',
};

ReferralsModel _$ReferralsModelFromJson(
  Map<String, dynamic> json,
) => ReferralsModel(
  rewards:
      (json['rewards'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry($enumDecode(_$ReferralPlanEnumMap, k), (e as num).toInt()),
      ) ??
      const {},
  referrals:
      (json['referrals'] as List<dynamic>?)
          ?.map((e) => ClubReferralModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$ReferralsModelToJson(ReferralsModel instance) =>
    <String, dynamic>{
      'rewards': instance.rewards.map(
        (k, e) => MapEntry(_$ReferralPlanEnumMap[k]!, e),
      ),
      'referrals': instance.referrals.map((e) => e.toJson()).toList(),
    };

ProductModel _$ProductModelFromJson(Map<String, dynamic> json) => ProductModel(
  id: json['id'] as String,
  name: json['name'] as String,
  category: $enumDecode(
    _$ProductCategoryEnumMap,
    json['category'],
    unknownValue: ProductCategory.allies,
  ),
  listPrice: (json['list_price'] as num).toInt(),
  freemiumPrice: (json['freemium_price'] as num).toInt(),
  proPrice: (json['pro_price'] as num).toInt(),
  brand: json['brand'] == null
      ? null
      : BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
  description: json['description'] as String? ?? '',
  margin: (json['margin'] as num?)?.toInt(),
  sizes:
      (json['sizes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  stock: (json['stock'] as num?)?.toInt() ?? 1,
  physical: json['physical'] as bool? ?? true,
);

Map<String, dynamic> _$ProductModelToJson(ProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'category': _$ProductCategoryEnumMap[instance.category]!,
      'brand': instance.brand?.toJson(),
      'description': instance.description,
      'list_price': instance.listPrice,
      'freemium_price': instance.freemiumPrice,
      'pro_price': instance.proPrice,
      'margin': instance.margin,
      'sizes': instance.sizes,
      'stock': instance.stock,
      'physical': instance.physical,
    };

const _$ProductCategoryEnumMap = {
  ProductCategory.rides: 'rides',
  ProductCategory.runs: 'runs',
  ProductCategory.experiences: 'experiences',
  ProductCategory.jersey: 'jersey',
  ProductCategory.allies: 'allies',
};

CartLineModel _$CartLineModelFromJson(Map<String, dynamic> json) =>
    CartLineModel(
      id: json['id'] as String,
      product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
      size: json['size'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$CartLineModelToJson(CartLineModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'product': instance.product.toJson(),
      'size': instance.size,
      'quantity': instance.quantity,
    };

CartModel _$CartModelFromJson(Map<String, dynamic> json) => CartModel(
  lines:
      (json['lines'] as List<dynamic>?)
          ?.map((e) => CartLineModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$CartModelToJson(CartModel instance) => <String, dynamic>{
  'lines': instance.lines.map((e) => e.toJson()).toList(),
};

PointsQuoteModel _$PointsQuoteModelFromJson(Map<String, dynamic> json) =>
    PointsQuoteModel(
      subtotal: (json['subtotal'] as num).toInt(),
      pointsCap: (json['points_cap'] as num).toInt(),
      pointsUsed: (json['points_used'] as num).toInt(),
      brandPointsUsed: (json['brand_points_used'] as num?)?.toInt() ?? 0,
      blocked: $enumDecodeNullable(
        _$RedeemBlockEnumMap,
        json['blocked'],
        unknownValue: JsonKey.nullForUndefinedEnumValue,
      ),
    );

Map<String, dynamic> _$PointsQuoteModelToJson(PointsQuoteModel instance) =>
    <String, dynamic>{
      'subtotal': instance.subtotal,
      'points_cap': instance.pointsCap,
      'points_used': instance.pointsUsed,
      'brand_points_used': instance.brandPointsUsed,
      'blocked': _$RedeemBlockEnumMap[instance.blocked],
    };

const _$RedeemBlockEnumMap = {
  RedeemBlock.level: 'level',
  RedeemBlock.minimum: 'minimum',
  RedeemBlock.storeDisabled: 'storeDisabled',
};

OrderLineModel _$OrderLineModelFromJson(Map<String, dynamic> json) =>
    OrderLineModel(
      name: json['name'] as String,
      listPrice: (json['list_price'] as num).toInt(),
      price: (json['price'] as num).toInt(),
      size: json['size'] as String?,
      brand: json['brand'] == null
          ? null
          : BrandModel.fromJson(json['brand'] as Map<String, dynamic>),
      discountPercent: (json['discount_percent'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$OrderLineModelToJson(OrderLineModel instance) =>
    <String, dynamic>{
      'name': instance.name,
      'size': instance.size,
      'brand': instance.brand?.toJson(),
      'list_price': instance.listPrice,
      'price': instance.price,
      'discount_percent': instance.discountPercent,
    };

OrderModel _$OrderModelFromJson(Map<String, dynamic> json) => OrderModel(
  id: json['id'] as String,
  number: json['number'] as String,
  lines: (json['lines'] as List<dynamic>)
      .map((e) => OrderLineModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  status: $enumDecode(
    _$OrderStatusEnumMap,
    json['status'],
    unknownValue: OrderStatus.paymentPending,
  ),
  createdAt: DateTime.parse(json['created_at'] as String),
  subtotal: (json['subtotal'] as num).toInt(),
  pointsUsed: (json['points_used'] as num?)?.toInt() ?? 0,
  money: (json['money'] as num?)?.toInt() ?? 0,
  reference: json['reference'] as String?,
  reservedUntil: json['reserved_until'] == null
      ? null
      : DateTime.parse(json['reserved_until'] as String),
  paidAt: json['paid_at'] == null
      ? null
      : DateTime.parse(json['paid_at'] as String),
  shippedAt: json['shipped_at'] == null
      ? null
      : DateTime.parse(json['shipped_at'] as String),
  carrier: json['carrier'] as String?,
  tracking: json['tracking'] as String?,
  estimatedAt: json['estimated_at'] == null
      ? null
      : DateTime.parse(json['estimated_at'] as String),
  deliveredAt: json['delivered_at'] == null
      ? null
      : DateTime.parse(json['delivered_at'] as String),
  returnReason: $enumDecodeNullable(
    _$ReturnReasonEnumMap,
    json['return_reason'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
  returnRequestedAt: json['return_requested_at'] == null
      ? null
      : DateTime.parse(json['return_requested_at'] as String),
);

Map<String, dynamic> _$OrderModelToJson(OrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
      'status': _$OrderStatusEnumMap[instance.status]!,
      'created_at': instance.createdAt.toIso8601String(),
      'subtotal': instance.subtotal,
      'points_used': instance.pointsUsed,
      'money': instance.money,
      'reference': instance.reference,
      'reserved_until': instance.reservedUntil?.toIso8601String(),
      'paid_at': instance.paidAt?.toIso8601String(),
      'shipped_at': instance.shippedAt?.toIso8601String(),
      'carrier': instance.carrier,
      'tracking': instance.tracking,
      'estimated_at': instance.estimatedAt?.toIso8601String(),
      'delivered_at': instance.deliveredAt?.toIso8601String(),
      'return_reason': _$ReturnReasonEnumMap[instance.returnReason],
      'return_requested_at': instance.returnRequestedAt?.toIso8601String(),
    };

const _$OrderStatusEnumMap = {
  OrderStatus.awaitingPayment: 'awaitingPayment',
  OrderStatus.paymentPending: 'paymentPending',
  OrderStatus.paymentRejected: 'paymentRejected',
  OrderStatus.paid: 'paid',
  OrderStatus.shipped: 'shipped',
  OrderStatus.delivered: 'delivered',
  OrderStatus.returnRequested: 'returnRequested',
  OrderStatus.returned: 'returned',
  OrderStatus.cancelled: 'cancelled',
};

const _$ReturnReasonEnumMap = {
  ReturnReason.sizeDoesNotFit: 'sizeDoesNotFit',
  ReturnReason.defective: 'defective',
  ReturnReason.other: 'other',
};
