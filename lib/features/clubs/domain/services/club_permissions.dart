import '../../../../core/domain/team_rules.dart';
import '../entities/club.dart';
import '../entities/club_member.dart';

/// Lo que se puede hacer en un club.
enum ClubAction {
  viewContent,
  viewMembers,
  chat,

  /// Responder a eventos y participar en retos.
  participate,
  seeBenefits,
  invite,
  leave,
  edit,
  reviewRequests,
  changeRole,
  removeMember,
  createEvent,
  createChallenge,
  publishHighlight,
  delete,
}

/// Modelo de permisos: función pura de mi relación con el club, mi rol y su
/// visibilidad. La interfaz no muestra lo que no se puede hacer; el backend
/// aplica lo mismo. Los roles de staff van en `features/staff`; las reglas
/// que comparten (último administrador, uno mismo) están en [TeamRules].
abstract final class ClubPermissions {
  static bool can(Club club, ClubAction action) => switch (action) {
    ClubAction.viewContent ||
    ClubAction.viewMembers => club.isMember || !club.isPrivate,
    ClubAction.chat ||
    ClubAction.participate ||
    ClubAction.seeBenefits ||
    ClubAction.invite ||
    // El único administrador puede pedirlo, pero antes asigna a otro.
    ClubAction.leave => club.isMember,
    ClubAction.edit ||
    ClubAction.reviewRequests ||
    ClubAction.changeRole ||
    ClubAction.removeMember ||
    ClubAction.createEvent ||
    ClubAction.createChallenge ||
    ClubAction.publishHighlight => club.isAdmin,
    // Con más administradores, uno solo no decide borrar el club.
    ClubAction.delete => club.isSoleAdmin,
  };

  /// Cambiar el rol de [target]. El único administrador no se lo quita.
  static bool canChangeRole(Club club, ClubMember target) =>
      can(club, ClubAction.changeRole) &&
      !TeamRules.isLastAdmin(
        isAdmin: target.isAdmin,
        adminCount: club.adminCount,
      );

  /// Expulsar a [target]: no a mí, ni a otro administrador (antes hay que
  /// quitarle el rol).
  static bool canRemove(Club club, ClubMember target, {String? myId}) =>
      can(club, ClubAction.removeMember) &&
      !target.isAdmin &&
      !TeamRules.isSelf(target.person.id, myId);
}
