/// Cada cuánto se paga (PAG-007).
enum PlanPeriod { monthly, quarterly, semiannual, annual }

/// Pasarela con la que se paga el plan: Wompi en pesos (tarjeta o Nequi)
/// o Stripe en dólares, en su página (PAG-011).
enum PaymentGateway { wompi, stripe }

/// Un plan Pro. Los precios llegan ya formateados por el servidor, con su
/// moneda: la app no calcula ni convierte precios.
class ProPlan {
  const ProPlan({
    required this.id,
    required this.period,
    required this.price,
    required this.days,
    this.perMonth,
  });

  final String id;
  final PlanPeriod period;

  /// «$ 49.000» o «US$ 19,99».
  final String price;

  /// Duración del ciclo («cada 30 días»).
  final int days;

  /// Lo que equivale al mes («$ 41.667»), si no es el mensual.
  final String? perMonth;

  @override
  bool operator ==(Object other) =>
      other is ProPlan &&
      other.id == id &&
      other.period == period &&
      other.price == price;

  @override
  int get hashCode => Object.hash(id, period, price);
}

/// Los planes que se pueden comprar.
class PlanCatalog {
  const PlanCatalog({
    required this.plans,
    this.gateway = PaymentGateway.wompi,
    this.fromPerMonth,
  });

  /// Del más corto al más largo.
  final List<ProPlan> plans;
  final PaymentGateway gateway;

  /// «Desde $ 29.083 al mes con el plan anual» (PAG-002).
  final String? fromPerMonth;

  ProPlan? byId(String? id) {
    for (final p in plans) {
      if (p.id == id) return p;
    }
    return null;
  }

  ProPlan? byPeriod(PlanPeriod period) {
    for (final p in plans) {
      if (p.period == period) return p;
    }
    return null;
  }
}
