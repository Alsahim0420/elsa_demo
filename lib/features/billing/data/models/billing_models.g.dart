// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'billing_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProPlanModel _$ProPlanModelFromJson(Map<String, dynamic> json) => ProPlanModel(
  id: json['id'] as String,
  period: $enumDecode(_$PlanPeriodEnumMap, json['period']),
  price: json['price'] as String,
  days: (json['days'] as num).toInt(),
  perMonth: json['per_month'] as String?,
);

Map<String, dynamic> _$ProPlanModelToJson(ProPlanModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'period': _$PlanPeriodEnumMap[instance.period]!,
      'price': instance.price,
      'days': instance.days,
      'per_month': instance.perMonth,
    };

const _$PlanPeriodEnumMap = {
  PlanPeriod.monthly: 'monthly',
  PlanPeriod.quarterly: 'quarterly',
  PlanPeriod.semiannual: 'semiannual',
  PlanPeriod.annual: 'annual',
};

PlanCatalogModel _$PlanCatalogModelFromJson(Map<String, dynamic> json) =>
    PlanCatalogModel(
      plans: (json['plans'] as List<dynamic>)
          .map((e) => ProPlanModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      gateway:
          $enumDecodeNullable(_$PaymentGatewayEnumMap, json['gateway']) ??
          PaymentGateway.wompi,
      fromPerMonth: json['from_per_month'] as String?,
    );

Map<String, dynamic> _$PlanCatalogModelToJson(PlanCatalogModel instance) =>
    <String, dynamic>{
      'plans': instance.plans.map((e) => e.toJson()).toList(),
      'gateway': _$PaymentGatewayEnumMap[instance.gateway]!,
      'from_per_month': instance.fromPerMonth,
    };

const _$PaymentGatewayEnumMap = {
  PaymentGateway.wompi: 'wompi',
  PaymentGateway.stripe: 'stripe',
};

PaymentMethodModel _$PaymentMethodModelFromJson(Map<String, dynamic> json) =>
    PaymentMethodModel(
      id: json['id'] as String,
      kind: $enumDecode(_$PaymentMethodKindEnumMap, json['kind']),
      label: json['label'] as String,
    );

Map<String, dynamic> _$PaymentMethodModelToJson(PaymentMethodModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$PaymentMethodKindEnumMap[instance.kind]!,
      'label': instance.label,
    };

const _$PaymentMethodKindEnumMap = {
  PaymentMethodKind.card: 'card',
  PaymentMethodKind.nequi: 'nequi',
};

QueuedAccessModel _$QueuedAccessModelFromJson(Map<String, dynamic> json) =>
    QueuedAccessModel(
      kind: $enumDecode(_$QueuedKindEnumMap, json['kind']),
      until: DateTime.parse(json['until'] as String),
      plan: json['plan'] == null
          ? null
          : ProPlanModel.fromJson(json['plan'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$QueuedAccessModelToJson(QueuedAccessModel instance) =>
    <String, dynamic>{
      'kind': _$QueuedKindEnumMap[instance.kind]!,
      'until': instance.until.toIso8601String(),
      'plan': instance.plan?.toJson(),
    };

const _$QueuedKindEnumMap = {QueuedKind.paid: 'paid', QueuedKind.gift: 'gift'};

TrialExtensionModel _$TrialExtensionModelFromJson(Map<String, dynamic> json) =>
    TrialExtensionModel(
      giftValid: json['gift_valid'] as bool,
      endsAt: DateTime.parse(json['ends_at'] as String),
      chargeFrom: DateTime.parse(json['charge_from'] as String),
    );

Map<String, dynamic> _$TrialExtensionModelToJson(
  TrialExtensionModel instance,
) => <String, dynamic>{
  'gift_valid': instance.giftValid,
  'ends_at': instance.endsAt.toIso8601String(),
  'charge_from': instance.chargeFrom.toIso8601String(),
};

SubscriptionModel _$SubscriptionModelFromJson(
  Map<String, dynamic> json,
) => SubscriptionModel(
  status: $enumDecode(
    _$SubscriptionStatusEnumMap,
    json['status'],
    unknownValue: SubscriptionStatus.freemium,
  ),
  registeredAt: DateTime.parse(json['registered_at'] as String),
  plan: json['plan'] == null
      ? null
      : ProPlanModel.fromJson(json['plan'] as Map<String, dynamic>),
  endsAt: json['ends_at'] == null
      ? null
      : DateTime.parse(json['ends_at'] as String),
  renews: json['renews'] as bool? ?? false,
  nextChargeAt: json['next_charge_at'] == null
      ? null
      : DateTime.parse(json['next_charge_at'] as String),
  nextChargePrice: json['next_charge_price'] as String?,
  method: json['method'] == null
      ? null
      : PaymentMethodModel.fromJson(json['method'] as Map<String, dynamic>),
  scheduledPlan: json['scheduled_plan'] == null
      ? null
      : ProPlanModel.fromJson(json['scheduled_plan'] as Map<String, dynamic>),
  queued: json['queued'] == null
      ? null
      : QueuedAccessModel.fromJson(json['queued'] as Map<String, dynamic>),
  trialDaysUsed: (json['trial_days_used'] as num?)?.toInt() ?? 0,
  trialDaysTotal: (json['trial_days_total'] as num?)?.toInt() ?? 0,
  trialExtended: json['trial_extended'] as bool? ?? false,
  extension: json['extension'] == null
      ? null
      : TrialExtensionModel.fromJson(json['extension'] as Map<String, dynamic>),
  trialAvailable: json['trial_available'] as bool? ?? false,
  pendingPlan: json['pending_plan'] == null
      ? null
      : ProPlanModel.fromJson(json['pending_plan'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SubscriptionModelToJson(SubscriptionModel instance) =>
    <String, dynamic>{
      'status': _$SubscriptionStatusEnumMap[instance.status]!,
      'registered_at': instance.registeredAt.toIso8601String(),
      'plan': instance.plan?.toJson(),
      'ends_at': instance.endsAt?.toIso8601String(),
      'renews': instance.renews,
      'next_charge_at': instance.nextChargeAt?.toIso8601String(),
      'next_charge_price': instance.nextChargePrice,
      'method': instance.method?.toJson(),
      'scheduled_plan': instance.scheduledPlan?.toJson(),
      'queued': instance.queued?.toJson(),
      'trial_days_used': instance.trialDaysUsed,
      'trial_days_total': instance.trialDaysTotal,
      'trial_extended': instance.trialExtended,
      'extension': instance.extension?.toJson(),
      'trial_available': instance.trialAvailable,
      'pending_plan': instance.pendingPlan?.toJson(),
    };

const _$SubscriptionStatusEnumMap = {
  SubscriptionStatus.freemium: 'freemium',
  SubscriptionStatus.trial: 'trial',
  SubscriptionStatus.active: 'active',
  SubscriptionStatus.gracePeriod: 'gracePeriod',
  SubscriptionStatus.expired: 'expired',
};

DiscountQuoteModel _$DiscountQuoteModelFromJson(Map<String, dynamic> json) =>
    DiscountQuoteModel(
      code: json['code'] as String,
      planId: json['plan_id'] as String,
      priceToday: json['price_today'] as String,
      free: json['free'] as bool? ?? false,
    );

Map<String, dynamic> _$DiscountQuoteModelToJson(DiscountQuoteModel instance) =>
    <String, dynamic>{
      'code': instance.code,
      'plan_id': instance.planId,
      'price_today': instance.priceToday,
      'free': instance.free,
    };

PaymentContractsModel _$PaymentContractsModelFromJson(
  Map<String, dynamic> json,
) => PaymentContractsModel(
  regulationUrl: json['regulation_url'] as String,
  dataPolicyUrl: json['data_policy_url'] as String,
  processor: json['processor'] as String,
);

Map<String, dynamic> _$PaymentContractsModelToJson(
  PaymentContractsModel instance,
) => <String, dynamic>{
  'regulation_url': instance.regulationUrl,
  'data_policy_url': instance.dataPolicyUrl,
  'processor': instance.processor,
};

PurchaseRequestModel _$PurchaseRequestModelFromJson(
  Map<String, dynamic> json,
) => PurchaseRequestModel(
  planId: json['plan_id'] as String,
  mode: $enumDecode(_$CheckoutModeEnumMap, json['mode']),
  methodId: json['method_id'] as String?,
  code: json['code'] as String?,
);

Map<String, dynamic> _$PurchaseRequestModelToJson(
  PurchaseRequestModel instance,
) => <String, dynamic>{
  'plan_id': instance.planId,
  'mode': _$CheckoutModeEnumMap[instance.mode]!,
  'method_id': ?instance.methodId,
  'code': ?instance.code,
};

const _$CheckoutModeEnumMap = {
  CheckoutMode.subscribe: 'subscribe',
  CheckoutMode.oneTime: 'oneTime',
  CheckoutMode.extendTrial: 'extendTrial',
  CheckoutMode.updateMethod: 'updateMethod',
};
