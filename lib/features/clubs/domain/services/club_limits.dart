/// Límites del plan (Penpot · «15 · Staff y roles», STF-007, `join_club`).
abstract final class ClubLimits {
  /// Clubes a los que se puede unir alguien con el plan Free, contando las
  /// solicitudes pendientes. Premium no tiene límite.
  static const freeClubs = 5;
}
