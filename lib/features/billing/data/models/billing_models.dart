import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/payment.dart';
import '../../domain/entities/pro_plan.dart';
import '../../domain/entities/subscription.dart';

part 'billing_models.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class ProPlanModel {
  const ProPlanModel({
    required this.id,
    required this.period,
    required this.price,
    required this.days,
    this.perMonth,
  });

  factory ProPlanModel.fromJson(Map<String, dynamic> json) =>
      _$ProPlanModelFromJson(json);

  factory ProPlanModel.fromEntity(ProPlan p) => ProPlanModel(
    id: p.id,
    period: p.period,
    price: p.price,
    days: p.days,
    perMonth: p.perMonth,
  );

  final String id;
  final PlanPeriod period;

  /// Ya formateado, con su moneda: la app no calcula precios.
  final String price;
  final int days;
  final String? perMonth;

  Map<String, dynamic> toJson() => _$ProPlanModelToJson(this);

  ProPlan toEntity() => ProPlan(
    id: id,
    period: period,
    price: price,
    days: days,
    perMonth: perMonth,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class PlanCatalogModel {
  const PlanCatalogModel({
    required this.plans,
    this.gateway = PaymentGateway.wompi,
    this.fromPerMonth,
  });

  factory PlanCatalogModel.fromJson(Map<String, dynamic> json) =>
      _$PlanCatalogModelFromJson(json);

  final List<ProPlanModel> plans;
  final PaymentGateway gateway;
  final String? fromPerMonth;

  Map<String, dynamic> toJson() => _$PlanCatalogModelToJson(this);

  PlanCatalog toEntity() => PlanCatalog(
    plans: [for (final p in plans) p.toEntity()],
    gateway: gateway,
    fromPerMonth: fromPerMonth,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class PaymentMethodModel {
  const PaymentMethodModel({
    required this.id,
    required this.kind,
    required this.label,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentMethodModelFromJson(json);

  factory PaymentMethodModel.fromEntity(PaymentMethod m) =>
      PaymentMethodModel(id: m.id, kind: m.kind, label: m.label);

  final String id;
  final PaymentMethodKind kind;
  final String label;

  Map<String, dynamic> toJson() => _$PaymentMethodModelToJson(this);

  PaymentMethod toEntity() => PaymentMethod(id: id, kind: kind, label: label);
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class QueuedAccessModel {
  const QueuedAccessModel({required this.kind, required this.until, this.plan});

  factory QueuedAccessModel.fromJson(Map<String, dynamic> json) =>
      _$QueuedAccessModelFromJson(json);

  final QueuedKind kind;
  final DateTime until;
  final ProPlanModel? plan;

  Map<String, dynamic> toJson() => _$QueuedAccessModelToJson(this);

  QueuedAccess toEntity() =>
      QueuedAccess(kind: kind, until: until, plan: plan?.toEntity());
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TrialExtensionModel {
  const TrialExtensionModel({
    required this.giftValid,
    required this.endsAt,
    required this.chargeFrom,
  });

  factory TrialExtensionModel.fromJson(Map<String, dynamic> json) =>
      _$TrialExtensionModelFromJson(json);

  final bool giftValid;
  final DateTime endsAt;
  final DateTime chargeFrom;

  Map<String, dynamic> toJson() => _$TrialExtensionModelToJson(this);

  TrialExtension toEntity() => TrialExtension(
    giftValid: giftValid,
    endsAt: endsAt,
    chargeFrom: chargeFrom,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class SubscriptionModel {
  const SubscriptionModel({
    required this.status,
    required this.registeredAt,
    this.plan,
    this.endsAt,
    this.renews = false,
    this.nextChargeAt,
    this.nextChargePrice,
    this.method,
    this.scheduledPlan,
    this.queued,
    this.trialDaysUsed = 0,
    this.trialDaysTotal = 0,
    this.trialExtended = false,
    this.extension,
    this.trialAvailable = false,
    this.pendingPlan,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionModelFromJson(json);

  factory SubscriptionModel.fromEntity(Subscription s) => SubscriptionModel(
    status: s.status,
    registeredAt: s.registeredAt,
    plan: _plan(s.plan),
    endsAt: s.endsAt,
    renews: s.renews,
    nextChargeAt: s.nextChargeAt,
    nextChargePrice: s.nextChargePrice,
    method: s.method == null ? null : PaymentMethodModel.fromEntity(s.method!),
    scheduledPlan: _plan(s.scheduledPlan),
    queued: s.queued == null
        ? null
        : QueuedAccessModel(
            kind: s.queued!.kind,
            until: s.queued!.until,
            plan: _plan(s.queued!.plan),
          ),
    trialDaysUsed: s.trialDaysUsed,
    trialDaysTotal: s.trialDaysTotal,
    trialExtended: s.trialExtended,
    extension: s.extension == null
        ? null
        : TrialExtensionModel(
            giftValid: s.extension!.giftValid,
            endsAt: s.extension!.endsAt,
            chargeFrom: s.extension!.chargeFrom,
          ),
    trialAvailable: s.trialAvailable,
    pendingPlan: _plan(s.pendingPlan),
  );

  static ProPlanModel? _plan(ProPlan? p) =>
      p == null ? null : ProPlanModel.fromEntity(p);

  /// Un estado que la app no conoce se trata como Freemium.
  @JsonKey(unknownEnumValue: SubscriptionStatus.freemium)
  final SubscriptionStatus status;
  final DateTime registeredAt;
  final ProPlanModel? plan;
  final DateTime? endsAt;
  final bool renews;
  final DateTime? nextChargeAt;
  final String? nextChargePrice;
  final PaymentMethodModel? method;
  final ProPlanModel? scheduledPlan;
  final QueuedAccessModel? queued;
  final int trialDaysUsed;
  final int trialDaysTotal;
  final bool trialExtended;
  final TrialExtensionModel? extension;
  final bool trialAvailable;
  final ProPlanModel? pendingPlan;

  Map<String, dynamic> toJson() => _$SubscriptionModelToJson(this);

  Subscription toEntity() => Subscription(
    status: status,
    registeredAt: registeredAt,
    plan: plan?.toEntity(),
    endsAt: endsAt,
    renews: renews,
    nextChargeAt: nextChargeAt,
    nextChargePrice: nextChargePrice,
    method: method?.toEntity(),
    scheduledPlan: scheduledPlan?.toEntity(),
    queued: queued?.toEntity(),
    trialDaysUsed: trialDaysUsed,
    trialDaysTotal: trialDaysTotal,
    trialExtended: trialExtended,
    extension: extension?.toEntity(),
    trialAvailable: trialAvailable,
    pendingPlan: pendingPlan?.toEntity(),
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class DiscountQuoteModel {
  const DiscountQuoteModel({
    required this.code,
    required this.planId,
    required this.priceToday,
    this.free = false,
  });

  factory DiscountQuoteModel.fromJson(Map<String, dynamic> json) =>
      _$DiscountQuoteModelFromJson(json);

  final String code;
  final String planId;
  final String priceToday;
  final bool free;

  Map<String, dynamic> toJson() => _$DiscountQuoteModelToJson(this);

  DiscountQuote toEntity() => DiscountQuote(
    code: code,
    planId: planId,
    priceToday: priceToday,
    free: free,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class PaymentContractsModel {
  const PaymentContractsModel({
    required this.regulationUrl,
    required this.dataPolicyUrl,
    required this.processor,
  });

  factory PaymentContractsModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentContractsModelFromJson(json);

  final String regulationUrl;
  final String dataPolicyUrl;
  final String processor;

  Map<String, dynamic> toJson() => _$PaymentContractsModelToJson(this);

  PaymentContracts toEntity() => PaymentContracts(
    regulationUrl: regulationUrl,
    dataPolicyUrl: dataPolicyUrl,
    processor: processor,
  );
}

/// Lo que se envía al comprar. El medio es el id que dio el servidor o el
/// token de la pasarela; nunca datos de la tarjeta.
@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class PurchaseRequestModel {
  const PurchaseRequestModel({
    required this.planId,
    required this.mode,
    this.methodId,
    this.code,
  });

  factory PurchaseRequestModel.fromJson(Map<String, dynamic> json) =>
      _$PurchaseRequestModelFromJson(json);

  final String planId;
  final CheckoutMode mode;
  final String? methodId;
  final String? code;

  Map<String, dynamic> toJson() => _$PurchaseRequestModelToJson(this);
}
