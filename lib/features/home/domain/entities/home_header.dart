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
  const HomeAccount({
    required this.premiumPeriod,
    this.premiumDaysLeft = 0,
    this.unreadNotifications = 0,
  });

  /// Periodo si la persona tiene Premium.
  final PremiumPeriod premiumPeriod;
  final int premiumDaysLeft;
  final int unreadNotifications;
}

/// Barra superior de Inicio: chip del plan y notificaciones sin leer.
class HomeHeader {
  const HomeHeader({required this.plan, this.unreadNotifications = 0});

  final PlanBadge plan;
  final int unreadNotifications;
}
