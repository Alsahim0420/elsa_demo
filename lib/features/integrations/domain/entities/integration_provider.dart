/// Cómo se conecta un proveedor.
enum ProviderKind {
  /// Cuenta del proveedor con OAuth (se vuelve a la app con «Vuelta de
  /// OAuth», ACT-004).
  oauth,

  /// Datos de salud del sistema con permiso (ACT-006).
  health,
}

/// Relojes, apps y datos de salud de «Dispositivos» (ACT-003), en el orden
/// de Penpot.
enum IntegrationProvider {
  garmin(ProviderKind.oauth),
  strava(ProviderKind.oauth),
  polar(ProviderKind.oauth),
  wahoo(ProviderKind.oauth),
  hammerhead(ProviderKind.oauth),
  appleHealth(ProviderKind.health);

  const IntegrationProvider(this.kind);
  final ProviderKind kind;

  bool get isHealth => kind == ProviderKind.health;
}
