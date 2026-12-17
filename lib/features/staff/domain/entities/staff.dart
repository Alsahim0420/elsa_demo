import '../../../../core/domain/person_ref.dart';

/// Dónde se tiene un rol de staff: ELSA como organización (back office) o
/// un club que opera con equipo propio.
enum StaffScopeKind { organization, club }

/// Roles de staff (propuesto: Penpot solo nombra «Admin» y «Staff» en el
/// back office web). En orden de rango: el primero puede más.
///
/// No son los roles del club (miembro y administrador), que deciden la
/// comunidad: chat, solicitudes y contenido. Los de staff deciden la
/// operación: quién invita, quién organiza, quién entrena y quién valida en
/// la puerta.
enum StaffRole { admin, organizer, coach, reception }

/// Lo que se puede hacer con un rol de staff.
enum StaffAction {
  /// Ver el equipo y sus roles.
  viewTeam,

  /// Invitar (y reenviar o revocar invitaciones).
  invite,
  changeRole,
  removeMember,

  /// Ver deportistas a cargo.
  viewAthletes,

  /// Asignar o quitar deportistas a un coach.
  manageAthletes,

  /// Validar entradas de los eventos del ámbito (EVT-026).
  checkIn,

  /// Elegir el staff de puerta de un evento (STF-006).
  assignDoor,

  /// Responder solicitudes para entrar al club.
  reviewRequests,

  /// Mandar un aviso al equipo.
  postAnnouncement,

  /// Crear y gestionar eventos del ámbito.
  manageEvents,
}

/// Un ámbito: la organización o un club.
class StaffScope {
  const StaffScope({
    required this.id,
    required this.name,
    required this.kind,
    this.logoUrl,
    this.memberCount = 0,
    this.adminCount = 1,
  });

  /// En un club es el id del club.
  final String id;
  final String name;
  final StaffScopeKind kind;
  final String? logoUrl;
  final int memberCount;

  /// Para la regla del último administrador.
  final int adminCount;

  bool get isClub => kind == StaffScopeKind.club;

  StaffScope copyWith({int? memberCount, int? adminCount}) => StaffScope(
    id: id,
    name: name,
    kind: kind,
    logoUrl: logoUrl,
    memberCount: memberCount ?? this.memberCount,
    adminCount: adminCount ?? this.adminCount,
  );
}

/// Mi rol en un ámbito: el «contexto» con el que trabajo.
class StaffAssignment {
  const StaffAssignment({required this.scope, required this.role});

  final StaffScope scope;
  final StaffRole role;

  String get scopeId => scope.id;

  StaffAssignment copyWith({StaffScope? scope, StaffRole? role}) =>
      StaffAssignment(scope: scope ?? this.scope, role: role ?? this.role);
}

/// Una persona del equipo.
class StaffMember {
  const StaffMember({
    required this.person,
    required this.email,
    required this.role,
    required this.since,
    this.athletes = 0,
  });

  final PersonRef person;
  final String email;
  final StaffRole role;
  final DateTime since;

  /// Deportistas a cargo (solo coach).
  final int athletes;

  String get id => person.id;
  bool get isAdmin => role == StaffRole.admin;

  StaffMember withRole(StaffRole role) => StaffMember(
    person: person,
    email: email,
    role: role,
    since: since,
    athletes: role == StaffRole.coach ? athletes : 0,
  );
}

/// Estado guardado de una invitación. «Vencida» no se guarda: sale de la
/// fecha (ver `StaffInviteRules.validity`).
enum StaffInviteStatus { pending, accepted, declined, revoked }

/// Lo que se puede hacer hoy con una invitación.
enum InviteValidity { valid, expired, used, declined, revoked }

/// Invitación a un ámbito con un rol.
class StaffInvite {
  const StaffInvite({
    required this.id,
    required this.code,
    required this.scope,
    required this.email,
    required this.role,
    required this.invitedBy,
    required this.sentAt,
    required this.expiresAt,
    this.status = StaffInviteStatus.pending,
  });

  final String id;

  /// Código para escribirlo a mano o abrir el enlace.
  final String code;
  final StaffScope scope;
  final String email;
  final StaffRole role;
  final PersonRef invitedBy;
  final DateTime sentAt;
  final DateTime expiresAt;
  final StaffInviteStatus status;

  /// Enlace para compartir (lo abre la app; propuesto).
  String get link => 'https://elsa360.app/staff/$code';

  StaffInvite copyWith({
    StaffInviteStatus? status,
    DateTime? sentAt,
    DateTime? expiresAt,
  }) => StaffInvite(
    id: id,
    code: code,
    scope: scope,
    email: email,
    role: role,
    invitedBy: invitedBy,
    sentAt: sentAt ?? this.sentAt,
    expiresAt: expiresAt ?? this.expiresAt,
    status: status ?? this.status,
  );
}

/// Datos para invitar.
class StaffInviteDraft {
  const StaffInviteDraft({required this.email, required this.role});

  final String email;
  final StaffRole role;
}

/// Deportista a cargo de un coach.
class StaffAthlete {
  const StaffAthlete({
    required this.person,
    this.coachId,
    this.goal = '',
    this.lastActivityAt,
  });

  final PersonRef person;

  /// `null`: sin coach.
  final String? coachId;

  /// «Gran Fondo Medellín».
  final String goal;
  final DateTime? lastActivityAt;

  String get id => person.id;

  StaffAthlete withCoach(String? coachId) => StaffAthlete(
    person: person,
    coachId: coachId,
    goal: goal,
    lastActivityAt: lastActivityAt,
  );
}

/// Filtro de la lista del equipo.
class StaffMembersQuery {
  const StaffMembersQuery(
    this.scopeId, {
    this.text = '',
    this.role,
    this.cursor,
  });

  final String scopeId;
  final String text;

  /// `null`: todos.
  final StaffRole? role;
  final String? cursor;
}
