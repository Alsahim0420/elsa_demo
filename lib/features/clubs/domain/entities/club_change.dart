import 'club.dart';
import 'club_content.dart';
import 'club_member.dart';

/// Cambio que deben reflejar a la vez Inicio, Comunidad, la búsqueda, el
/// detalle, los miembros y Mi Perfil.
sealed class ClubChange {
  const ClubChange();
}

/// Mi relación, mi rol, los conteos o los datos del club.
final class ClubUpdated extends ClubChange {
  const ClubUpdated(this.club);
  final Club club;
}

/// Eliminado.
final class ClubRemoved extends ClubChange {
  const ClubRemoved(this.clubId);
  final String clubId;
}

/// Entró, o cambió de rol.
final class MemberUpdated extends ClubChange {
  const MemberUpdated(this.clubId, this.member);
  final String clubId;
  final ClubMember member;
}

final class MemberRemoved extends ClubChange {
  const MemberRemoved(this.clubId, this.personId);
  final String clubId;
  final String personId;
}

final class RequestRemoved extends ClubChange {
  const RequestRemoved(this.clubId, this.requestId);
  final String clubId;
  final String requestId;
}

/// No se pudo responder: la solicitud vuelve.
final class RequestRestored extends ClubChange {
  const RequestRestored(this.clubId, this.request);
  final String clubId;
  final JoinRequest request;
}

/// Evento nuevo o con otra respuesta.
final class ClubEventChanged extends ClubChange {
  const ClubEventChanged(this.event);
  final ClubEvent event;
}

/// Reto nuevo, o en el que empecé (o no pude empezar) a participar.
final class ClubChallengeChanged extends ClubChange {
  const ClubChallengeChanged(this.challenge);
  final ClubChallenge challenge;
}

final class ClubHighlightAdded extends ClubChange {
  const ClubHighlightAdded(this.highlight);
  final ClubHighlight highlight;
}
