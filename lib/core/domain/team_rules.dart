/// Reglas comunes a los equipos con roles: los clubes (miembro y
/// administrador) y el staff (administrador, organizador, coach y
/// recepción). Puras: el backend aplica las mismas.
abstract final class TeamRules {
  /// Quitarle el rol o sacar a [isAdmin] dejaría el equipo sin ningún
  /// administrador.
  static bool isLastAdmin({required bool isAdmin, required int adminCount}) =>
      isAdmin && adminCount <= 1;

  /// La persona sobre la que se actúa soy yo.
  static bool isSelf(String targetId, String? myId) =>
      myId != null && targetId == myId;
}
