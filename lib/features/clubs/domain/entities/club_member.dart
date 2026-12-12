import '../../../../core/domain/person_ref.dart';
import 'club.dart';

class ClubMember {
  const ClubMember({required this.person, this.role = ClubRole.member});

  final PersonRef person;
  final ClubRole role;

  bool get isAdmin => role == ClubRole.admin;

  ClubMember withRole(ClubRole role) => ClubMember(person: person, role: role);
}

/// Solicitud para entrar a un club privado.
class JoinRequest {
  const JoinRequest({required this.id, required this.person});

  final String id;
  final PersonRef person;
}

/// Enlace para invitar a un club.
class ClubInvitation {
  const ClubInvitation(this.link);

  final String link;
}
