import '../entities/entitlements.dart';
import '../entities/subscription.dart';

/// Cómo se ve el chip del plan en la barra superior (PAG-001).
enum PlanChipKind {
  /// «Quiero ser Pro».
  wantPro,

  /// «Pro · 5 días» (prueba).
  trial,

  /// «PRO».
  pro,

  /// «Pro · 5 días» (termina y no se renueva).
  ending,

  /// «Renueva en 5 días».
  renewing,
}

class PlanChip {
  const PlanChip(this.kind, [this.days = 0]);
  final PlanChipKind kind;
  final int days;

  @override
  bool operator ==(Object other) =>
      other is PlanChip && other.kind == kind && other.days == days;

  @override
  int get hashCode => Object.hash(kind, days);

  @override
  String toString() => 'PlanChip($kind, $days)';
}

/// Variante de Mi plan (PAG-013).
enum MyPlanView {
  freemium,

  /// Prueba sin medio de pago («Te quedan 5 días»).
  trial,

  /// Prueba extendida: con plan y medio para cuando termine.
  trialWithPlan,

  /// Pagado y se renueva.
  renewing,

  /// Pagado y no se renueva («Tu Pro termina el …»).
  ending,

  /// Otro plan pagado empieza cuando termine este.
  queuedPaid,

  /// Días de regalo empiezan cuando termine este.
  queuedGift,

  /// No se pudo cobrar la renovación.
  grace,
}

/// Reglas de la suscripción. Puras: reciben `now` en hora local. El
/// servidor decide; esto solo dice qué mostrar con lo que dijo y la fecha.
abstract final class SubscriptionRules {
  /// Días antes del fin en que el chip avisa (propuesto).
  static const soonDays = 7;

  /// Últimos días de prueba con la tarjeta «Elige tu plan» (PAG-001).
  static const trialEndingDays = 3;

  /// Meses de coach de nutrición en Freemium (PAG-002).
  static const freeNutritionMonths = 2;

  static DateTime _day(DateTime d) {
    final l = d.toLocal();
    return DateTime(l.year, l.month, l.day);
  }

  /// Días de calendario que quedan hasta [Subscription.endsAt] (0 si ya
  /// pasó o no hay fecha).
  static int daysLeft(Subscription s, DateTime now) {
    final end = s.endsAt;
    if (end == null) return 0;
    final d = _day(end).difference(_day(now)).inDays;
    return d < 0 ? 0 : d;
  }

  static bool _before(DateTime? end, DateTime now) =>
      end != null && now.isBefore(end);

  /// El estado contando la fecha: la prueba o el periodo sin renovación
  /// que ya pasaron cuentan como terminados aunque el servidor no lo haya
  /// dicho todavía.
  static SubscriptionStatus effectiveStatus(Subscription s, DateTime now) =>
      switch (s.status) {
        SubscriptionStatus.trial =>
          _before(s.endsAt, now)
              ? SubscriptionStatus.trial
              : SubscriptionStatus.freemium,
        SubscriptionStatus.active =>
          s.renews || _before(s.endsAt, now)
              ? SubscriptionStatus.active
              : SubscriptionStatus.expired,
        SubscriptionStatus.gracePeriod =>
          _before(s.endsAt, now)
              ? SubscriptionStatus.gracePeriod
              : SubscriptionStatus.expired,
        final other => other,
      };

  /// ¿Tiene Pro ahora? Con renovación activa sigue en Pro mientras el
  /// servidor confirma el cobro.
  static bool isPro(Subscription? s, DateTime now) {
    if (s == null) return false;
    return switch (effectiveStatus(s, now)) {
      SubscriptionStatus.trial ||
      SubscriptionStatus.active ||
      SubscriptionStatus.gracePeriod => true,
      _ => false,
    };
  }

  static PlanChip chip(Subscription? s, DateTime now) {
    if (s == null) return const PlanChip(PlanChipKind.wantPro);
    final days = daysLeft(s, now);
    return switch (effectiveStatus(s, now)) {
      SubscriptionStatus.trial => PlanChip(PlanChipKind.trial, days),
      SubscriptionStatus.active when s.queued != null => const PlanChip(
        PlanChipKind.pro,
      ),
      SubscriptionStatus.active when days <= soonDays => PlanChip(
        s.renews ? PlanChipKind.renewing : PlanChipKind.ending,
        days,
      ),
      SubscriptionStatus.active ||
      SubscriptionStatus.gracePeriod => const PlanChip(PlanChipKind.pro),
      _ => const PlanChip(PlanChipKind.wantPro),
    };
  }

  /// Últimos 3 días de la prueba: Inicio muestra «Elige tu plan».
  static bool trialEnding(Subscription? s, DateTime now) =>
      s != null &&
      effectiveStatus(s, now) == SubscriptionStatus.trial &&
      !s.trialExtended &&
      daysLeft(s, now) <= trialEndingDays;

  static bool canExtendTrial(Subscription? s, DateTime now) =>
      s != null &&
      effectiveStatus(s, now) == SubscriptionStatus.trial &&
      !s.trialExtended &&
      s.extension != null;

  /// «Cancelar la renovación» (PAG-015).
  static bool canCancel(Subscription s, DateTime now) =>
      s.renews &&
      switch (effectiveStatus(s, now)) {
        SubscriptionStatus.trial ||
        SubscriptionStatus.active ||
        SubscriptionStatus.gracePeriod => true,
        _ => false,
      };

  /// «Cambiar de plan» (PAG-014). Con otro plan pagado en cola, no.
  static bool canChangePlan(Subscription s, DateTime now) =>
      s.queued?.kind != QueuedKind.paid &&
      switch (effectiveStatus(s, now)) {
        SubscriptionStatus.active || SubscriptionStatus.gracePeriod => true,
        SubscriptionStatus.trial => s.trialExtended,
        _ => false,
      };

  static MyPlanView view(Subscription s, DateTime now) {
    final status = effectiveStatus(s, now);
    return switch (status) {
      SubscriptionStatus.trial =>
        s.trialExtended && s.plan != null
            ? MyPlanView.trialWithPlan
            : MyPlanView.trial,
      SubscriptionStatus.gracePeriod => MyPlanView.grace,
      SubscriptionStatus.active => switch (s.queued?.kind) {
        QueuedKind.paid => MyPlanView.queuedPaid,
        QueuedKind.gift => MyPlanView.queuedGift,
        null => s.renews ? MyPlanView.renewing : MyPlanView.ending,
      },
      _ => MyPlanView.freemium,
    };
  }

  static DateTime nutritionUntil(Subscription s) {
    final r = s.registeredAt.toLocal();
    return DateTime(r.year, r.month + freeNutritionMonths, r.day);
  }
}

/// Derechos de acceso: suscripción + fecha → qué funciones tiene. Pura.
abstract final class EntitlementRules {
  static Entitlements of(Subscription? s, DateTime now) {
    if (s == null) return Entitlements.freemium;
    final pro = SubscriptionRules.isPro(s, now);
    return Entitlements(
      pro: pro,
      nutritionCoach: pro || now.isBefore(SubscriptionRules.nutritionUntil(s)),
    );
  }
}
