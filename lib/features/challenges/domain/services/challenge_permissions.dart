import '../../../clubs/domain/entities/club.dart';
import '../../../clubs/domain/services/club_permissions.dart';
import '../entities/challenge.dart';
import 'challenge_period.dart';

/// Por qué no se puede participar.
enum JoinBlock { alreadyIn, over, full, membersOnly }

/// Quién puede hacer qué con un reto. Los de un club usan el modelo de
/// permisos de clubes; los de ELSA los crea y edita el equipo (staff) en el
/// back office, no en la app.
abstract final class ChallengePermissions {
  /// `null` si puedo participar. [club] es obligatorio si el reto es de uno.
  static JoinBlock? joinBlock(Challenge c, DateTime now, {Club? club}) {
    if (c.joined) return JoinBlock.alreadyIn;
    if (c.isOver(now)) return JoinBlock.over;
    if (c.club != null &&
        (club == null || !ClubPermissions.can(club, ClubAction.participate))) {
      return JoinBlock.membersOnly;
    }
    return c.isFull ? JoinBlock.full : null;
  }

  /// De uno terminado no se sale: queda en el historial.
  static bool canLeave(Challenge c, DateTime now) => c.joined && !c.isOver(now);

  static bool canCreate(Club club) =>
      ClubPermissions.can(club, ClubAction.createChallenge);

  /// Editar o cerrar: quien administra su club, mientras no termine.
  static bool canManage(Challenge c, DateTime now, {Club? club}) =>
      c.club != null && club != null && canCreate(club) && !c.isOver(now);

  /// Una vez empezado, solo la descripción y alargar el final: lo demás
  /// cambiaría las reglas a mitad de camino (propuesto).
  static bool canEditGoal(Challenge c, DateTime now) =>
      c.phase(now) == ChallengePhase.upcoming;

  /// Inscribir un club en un reto de ELSA.
  static bool canEnroll(Challenge c, Club club, DateTime now) =>
      c.club == null && club.isAdmin && !c.isOver(now);
}
