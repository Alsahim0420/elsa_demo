import '../../../../core/domain/team_rules.dart';

/// Deporte principal de un club.
enum ClubSport { cycling, running }

/// Un club público deja ver su contenido y entrar al instante; uno privado
/// pide la aprobación de un administrador.
enum ClubVisibility { public, private }

/// Penpot solo define estos dos roles (no hay «dueño»): siempre queda al
/// menos un administrador.
enum ClubRole { member, admin }

/// Mi relación con un club.
enum ClubStanding { none, requested, rejected, member }

/// Lo mínimo para nombrar un club desde otro feature (eventos, retos,
/// chat).
class ClubRef {
  const ClubRef({required this.id, required this.name, this.logoUrl});

  final String id;
  final String name;
  final String? logoUrl;
}

/// Un club como lo ve la persona: con su relación y su rol.
class Club {
  const Club({
    required this.id,
    required this.name,
    required this.sport,
    required this.visibility,
    this.description = '',
    this.city = '',
    this.logoUrl,
    this.memberCount = 0,
    this.adminCount = 1,
    this.standing = ClubStanding.none,
    this.role = ClubRole.member,
    this.pendingRequests = 0,
    this.attendedEvents = 0,
    this.benefitsAvailable = 0,
  });

  final String id;
  final String name;
  final ClubSport sport;
  final ClubVisibility visibility;
  final String description;
  final String city;
  final String? logoUrl;
  final int memberCount;
  final int adminCount;
  final ClubStanding standing;

  /// Solo cuenta si [isMember].
  final ClubRole role;

  /// Solicitudes por responder (solo lo recibe un administrador).
  final int pendingRequests;

  /// «3 eventos · 1 beneficio disponible».
  final int attendedEvents;
  final int benefitsAvailable;

  bool get isPrivate => visibility == ClubVisibility.private;
  bool get isMember => standing == ClubStanding.member;
  bool get isAdmin => isMember && role == ClubRole.admin;

  /// Soy el único administrador: no puedo salir ni dejar el rol (CLUB-028).
  bool get isSoleAdmin =>
      TeamRules.isLastAdmin(isAdmin: isAdmin, adminCount: adminCount);

  ClubRef get ref => ClubRef(id: id, name: name, logoUrl: logoUrl);

  Club copyWith({
    int? memberCount,
    int? adminCount,
    ClubStanding? standing,
    ClubRole? role,
    int? pendingRequests,
  }) => Club(
    id: id,
    name: name,
    sport: sport,
    visibility: visibility,
    description: description,
    city: city,
    logoUrl: logoUrl,
    memberCount: memberCount ?? this.memberCount,
    adminCount: adminCount ?? this.adminCount,
    standing: standing ?? this.standing,
    role: role ?? this.role,
    pendingRequests: pendingRequests ?? this.pendingRequests,
    attendedEvents: attendedEvents,
    benefitsAvailable: benefitsAvailable,
  );

  /// Como queda al entrar (público) o al pedir entrada (privado).
  Club joined() => isPrivate
      ? copyWith(standing: ClubStanding.requested)
      : copyWith(
          standing: ClubStanding.member,
          role: ClubRole.member,
          memberCount: memberCount + 1,
        );

  /// Como queda al salir.
  Club left() => copyWith(
    standing: ClubStanding.none,
    role: ClubRole.member,
    memberCount: memberCount - 1,
    adminCount: isAdmin ? adminCount - 1 : adminCount,
    pendingRequests: 0,
  );
}

/// Datos para crear o editar un club.
class ClubDraft {
  const ClubDraft({
    this.name = '',
    this.description = '',
    this.city = '',
    this.sport = ClubSport.cycling,
    this.visibility = ClubVisibility.public,
    this.logoUrl,
  });

  factory ClubDraft.of(Club c) => ClubDraft(
    name: c.name,
    description: c.description,
    city: c.city,
    sport: c.sport,
    visibility: c.visibility,
    logoUrl: c.logoUrl,
  );

  final String name;
  final String description;
  final String city;
  final ClubSport sport;
  final ClubVisibility visibility;
  final String? logoUrl;

  ClubDraft copyWith({
    String? name,
    String? description,
    String? city,
    ClubSport? sport,
    ClubVisibility? visibility,
    String? logoUrl,
  }) => ClubDraft(
    name: name ?? this.name,
    description: description ?? this.description,
    city: city ?? this.city,
    sport: sport ?? this.sport,
    visibility: visibility ?? this.visibility,
    logoUrl: logoUrl ?? this.logoUrl,
  );

  /// Sin espacios sobrantes, como se guarda.
  ClubDraft trimmed() => copyWith(
    name: name.trim(),
    description: description.trim(),
    city: city.trim(),
  );

  @override
  bool operator ==(Object other) =>
      other is ClubDraft &&
      other.name == name &&
      other.description == description &&
      other.city == city &&
      other.sport == sport &&
      other.visibility == visibility &&
      other.logoUrl == logoUrl;

  @override
  int get hashCode =>
      Object.hash(name, description, city, sport, visibility, logoUrl);
}
