import '../../../../core/domain/team_rules.dart';
import '../entities/staff.dart';

/// Por qué no se puede cambiar el rol de alguien o sacarlo del equipo.
enum StaffDenial {
  /// Mi rol no lo permite.
  notAllowed,

  /// Soy yo («No puedes cambiar tus propios roles.», STF-002).
  self,

  /// Es el último administrador del ámbito.
  lastAdmin,
}

/// Matriz de permisos del staff (propuesta): función pura de rol + ámbito +
/// acción. La interfaz la usa para mostrar, ocultar y explicar; quien decide
/// es el backend, que aplica la misma tabla.
///
/// | Acción             | Admin | Organizador | Coach | Recepción |
/// |--------------------|:-----:|:-----------:|:-----:|:---------:|
/// | Ver el equipo      |  ✓    |     ✓       |  ✓    |    ✓      |
/// | Invitar            |  ✓    | ✓ (recepción) |     |           |
/// | Cambiar rol        |  ✓    |             |       |           |
/// | Sacar del equipo   |  ✓    | ✓ (recepción) |     |           |
/// | Ver deportistas    |  ✓    |             |  ✓    |           |
/// | Gestionar deport.  |  ✓    |             |  ✓    |           |
/// | Validar entradas   |  ✓    |     ✓       |       |    ✓      |
/// | Staff de puerta    |  ✓    |     ✓       |       |           |
/// | Solicitudes (club) |  ✓    |     ✓       |       |           |
/// | Avisos             |  ✓    |     ✓       |  ✓    |           |
/// | Eventos            |  ✓    |     ✓       |       |           |
abstract final class StaffPermissions {
  static bool can(StaffRole role, StaffScopeKind kind, StaffAction action) {
    final lead = role == StaffRole.admin || role == StaffRole.organizer;
    return switch (action) {
      StaffAction.viewTeam => true,
      StaffAction.invite ||
      StaffAction.removeMember ||
      StaffAction.assignDoor ||
      StaffAction.manageEvents => lead,
      StaffAction.changeRole => role == StaffRole.admin,
      StaffAction.viewAthletes ||
      StaffAction.manageAthletes =>
        role == StaffRole.admin || role == StaffRole.coach,
      StaffAction.checkIn => role != StaffRole.coach,
      // La organización no tiene solicitudes para entrar.
      StaffAction.reviewRequests => lead && kind == StaffScopeKind.club,
      StaffAction.postAnnouncement => role != StaffRole.reception,
    };
  }

  /// Atajo con mi rol en un ámbito.
  static bool allows(StaffAssignment? me, StaffAction action) =>
      me != null && can(me.role, me.scope.kind, action);

  /// Roles que puede dar quien tiene [mine]: el administrador, todos; el
  /// organizador, solo recepción (para armar la puerta de sus eventos).
  static List<StaffRole> assignable(StaffRole mine) => switch (mine) {
    StaffRole.admin => StaffRole.values,
    StaffRole.organizer => const [StaffRole.reception],
    StaffRole.coach || StaffRole.reception => const [],
  };

  /// ¿Puede [me] invitar con [role]?
  static bool canInvite(StaffAssignment me, StaffRole role) =>
      allows(me, StaffAction.invite) && assignable(me.role).contains(role);

  /// ¿Por qué [me] no puede pasar a [target] a otro rol? `null` si puede.
  /// Con [to] se mira también ese rol (no se asigna lo que no se puede
  /// dar).
  static StaffDenial? changeRoleDenial(
    StaffAssignment me,
    StaffMember target, {
    String? myId,
    StaffRole? to,
  }) {
    if (TeamRules.isSelf(target.id, myId)) return StaffDenial.self;
    if (!allows(me, StaffAction.changeRole)) return StaffDenial.notAllowed;
    if (to != null && !assignable(me.role).contains(to)) {
      return StaffDenial.notAllowed;
    }
    final staysAdmin = to == StaffRole.admin;
    if (!staysAdmin &&
        TeamRules.isLastAdmin(
          isAdmin: target.isAdmin,
          adminCount: me.scope.adminCount,
        )) {
      return StaffDenial.lastAdmin;
    }
    return null;
  }

  /// ¿Por qué [me] no puede sacar a [target] del equipo? `null` si puede.
  /// Solo se saca a quien tiene un rol que uno mismo puede dar.
  static StaffDenial? removeDenial(
    StaffAssignment me,
    StaffMember target, {
    String? myId,
  }) {
    if (TeamRules.isSelf(target.id, myId)) return StaffDenial.self;
    if (!allows(me, StaffAction.removeMember) ||
        !assignable(me.role).contains(target.role)) {
      return StaffDenial.notAllowed;
    }
    if (TeamRules.isLastAdmin(
      isAdmin: target.isAdmin,
      adminCount: me.scope.adminCount,
    )) {
      return StaffDenial.lastAdmin;
    }
    return null;
  }

  /// Puede asignar deportistas a cualquier coach (no solo a sí mismo).
  static bool assignsAnyCoach(StaffAssignment? me) =>
      me?.role == StaffRole.admin;

  /// Lo que gana o pierde alguien al pasar de [from] a [to]: acciones que
  /// tenía y ya no ([lost]) y las nuevas ([gained]).
  static ({List<StaffAction> lost, List<StaffAction> gained}) diff(
    StaffRole from,
    StaffRole to,
    StaffScopeKind kind,
  ) => (
    lost: [
      for (final a in StaffAction.values)
        if (can(from, kind, a) && !can(to, kind, a)) a,
    ],
    gained: [
      for (final a in StaffAction.values)
        if (!can(from, kind, a) && can(to, kind, a)) a,
    ],
  );
}

/// Reglas de las invitaciones (propuestas).
abstract final class StaffInviteRules {
  /// Vigencia desde que se envía (o reenvía).
  static const validFor = Duration(days: 7);

  static InviteValidity validity(StaffInvite i, DateTime now) =>
      switch (i.status) {
        StaffInviteStatus.accepted => InviteValidity.used,
        StaffInviteStatus.declined => InviteValidity.declined,
        StaffInviteStatus.revoked => InviteValidity.revoked,
        StaffInviteStatus.pending =>
          now.isBefore(i.expiresAt)
              ? InviteValidity.valid
              : InviteValidity.expired,
      };

  /// Reenviar renueva la vigencia: sirve vigente o vencida.
  static bool canResend(StaffInvite i, DateTime now) =>
      i.status == StaffInviteStatus.pending;

  /// Revocar solo tiene sentido si aún se puede usar.
  static bool canRevoke(StaffInvite i, DateTime now) =>
      validity(i, now) == InviteValidity.valid;

  /// Días que le quedan (al menos 1 mientras siga vigente).
  static int daysLeft(StaffInvite i, DateTime now) {
    final left = i.expiresAt.difference(now);
    if (left.isNegative) return 0;
    return (left.inHours / 24).ceil().clamp(1, validFor.inDays);
  }
}
