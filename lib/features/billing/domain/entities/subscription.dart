import 'payment.dart';
import 'pro_plan.dart';

/// Estado de la suscripción según el servidor (fuente de verdad).
enum SubscriptionStatus {
  /// Sin Pro.
  freemium,

  /// Días de Pro gratis.
  trial,

  /// Pro pagado (se renueva o termina con [Subscription.renews]).
  active,

  /// No se pudo cobrar la renovación: sigue en Pro hasta [Subscription.endsAt]
  /// (PAG-013 · Renovación rechazada).
  gracePeriod,

  /// Tuvo Pro y terminó.
  expired,
}

/// Lo que empieza cuando termina lo actual (PAG-013 · En cola y Regalo en
/// cola).
enum QueuedKind { paid, gift }

class QueuedAccess {
  const QueuedAccess({required this.kind, required this.until, this.plan});

  final QueuedKind kind;
  final DateTime until;
  final ProPlan? plan;
}

/// Extender la prueba inscribiendo el medio (PAG-012). Con regalo vigente
/// llega hasta 14 días; si el regalo venció, 7 días desde hoy.
class TrialExtension {
  const TrialExtension({
    required this.giftValid,
    required this.endsAt,
    required this.chargeFrom,
  });

  final bool giftValid;

  /// Hasta cuándo queda la prueba extendida.
  final DateTime endsAt;

  /// Desde cuándo se cobra (últimas 24 horas de la prueba).
  final DateTime chargeFrom;
}

/// La suscripción de la persona.
class Subscription {
  const Subscription({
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

  static Subscription freemium(DateTime registeredAt) => Subscription(
    status: SubscriptionStatus.freemium,
    registeredAt: registeredAt,
  );

  final SubscriptionStatus status;

  /// Para el coach de nutrición (2 meses desde el registro en Freemium).
  final DateTime registeredAt;

  /// Plan pagado, o el que sigue tras la prueba extendida.
  final ProPlan? plan;

  /// Fin de la prueba o del periodo pagado.
  final DateTime? endsAt;

  /// Renovación automática activa.
  final bool renews;
  final DateTime? nextChargeAt;
  final String? nextChargePrice;
  final PaymentMethod? method;

  /// Cambio programado para el próximo cobro (PAG-014).
  final ProPlan? scheduledPlan;
  final QueuedAccess? queued;

  /// «Usaste 2 de 7» (PAG-006).
  final int trialDaysUsed;
  final int trialDaysTotal;

  /// La prueba ya se extendió con medio de pago (PAG-013 · Prueba
  /// extendida).
  final bool trialExtended;

  /// `null` si no se puede extender.
  final TrialExtension? extension;

  /// Puede empezar 14 días de Pro sin tarjeta (PAG-003, variante).
  final bool trialAvailable;

  /// Pago único en validación (PAG-010 · Pago en proceso).
  final ProPlan? pendingPlan;

  Subscription copyWith({
    SubscriptionStatus? status,
    ProPlan? Function()? plan,
    DateTime? Function()? endsAt,
    bool? renews,
    DateTime? Function()? nextChargeAt,
    String? Function()? nextChargePrice,
    PaymentMethod? Function()? method,
    ProPlan? Function()? scheduledPlan,
    QueuedAccess? Function()? queued,
    int? trialDaysUsed,
    int? trialDaysTotal,
    bool? trialExtended,
    TrialExtension? Function()? extension,
    bool? trialAvailable,
    ProPlan? Function()? pendingPlan,
  }) => Subscription(
    status: status ?? this.status,
    registeredAt: registeredAt,
    plan: plan != null ? plan() : this.plan,
    endsAt: endsAt != null ? endsAt() : this.endsAt,
    renews: renews ?? this.renews,
    nextChargeAt: nextChargeAt != null ? nextChargeAt() : this.nextChargeAt,
    nextChargePrice: nextChargePrice != null
        ? nextChargePrice()
        : this.nextChargePrice,
    method: method != null ? method() : this.method,
    scheduledPlan: scheduledPlan != null ? scheduledPlan() : this.scheduledPlan,
    queued: queued != null ? queued() : this.queued,
    trialDaysUsed: trialDaysUsed ?? this.trialDaysUsed,
    trialDaysTotal: trialDaysTotal ?? this.trialDaysTotal,
    trialExtended: trialExtended ?? this.trialExtended,
    extension: extension != null ? extension() : this.extension,
    trialAvailable: trialAvailable ?? this.trialAvailable,
    pendingPlan: pendingPlan != null ? pendingPlan() : this.pendingPlan,
  );
}
