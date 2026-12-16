/// Cómo se ve el chip del plan en la barra superior.
enum PlanBadgeKind {
  /// Plan gratis: «Quiero ser Premium».
  free,

  /// Prueba de Premium: «5 días Premium».
  trial,

  /// Premium activo: «PREMIUM».
  premium,

  /// Premium a punto de renovarse: «Renueva en 5 días».
  renewing,
}

/// Periodo de Premium que informa el servidor.
enum PremiumPeriod { trial, active, renewing }

/// Chip del plan.
class PlanBadge {
  const PlanBadge(this.kind, {this.daysLeft = 0});

  final PlanBadgeKind kind;

  /// Días de prueba o hasta la renovación.
  final int daysLeft;

  bool get isFree => kind == PlanBadgeKind.free;
}

/// Datos de la cuenta que da el servidor para la barra superior.
class HomeAccount {
  const HomeAccount({required this.premiumPeriod, this.premiumDaysLeft = 0});

  /// Periodo si la persona tiene Premium.
  final PremiumPeriod premiumPeriod;
  final int premiumDaysLeft;
}

/// Barra superior de Inicio: chip del plan (el contador de la campana es
/// de `features/notifications`).
class HomeHeader {
  const HomeHeader({required this.plan});

  final PlanBadge plan;
}
