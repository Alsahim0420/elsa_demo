import '../../../../core/domain/person_ref.dart';

enum ClubHighlightKind { text, photo, route }

/// Publicación del club en «Destacados» (CLUB-023 y 032).
class ClubHighlight {
  const ClubHighlight({
    required this.id,
    required this.clubId,
    required this.kind,
    required this.text,
    required this.createdAt,
    this.photoUrl,
    this.pinned = false,
  });

  final String id;
  final String clubId;
  final ClubHighlightKind kind;
  final String text;
  final DateTime createdAt;
  final String? photoUrl;
  final bool pinned;

  /// Los fijos primero y, entre ellos, el más reciente arriba.
  static int compare(ClubHighlight a, ClubHighlight b) => a.pinned == b.pinned
      ? b.createdAt.compareTo(a.createdAt)
      : (a.pinned ? -1 : 1);
}

/// Mensaje del chat del club (CLUB-029).
class ClubMessage {
  const ClubMessage({
    required this.id,
    required this.author,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final PersonRef author;
  final String text;
  final DateTime sentAt;
}

enum ClubBenefitStatus { locked, unlocked, redeemed, soldOut }

/// Beneficio por participar en eventos del club (CLUB-034 y 035).
class ClubBenefit {
  const ClubBenefit({
    required this.title,
    required this.eventsRequired,
    required this.expiresAt,
    required this.status,
  });

  /// «20% en tienda» (lo escribe el club).
  final String title;
  final int eventsRequired;
  final DateTime expiresAt;
  final ClubBenefitStatus status;
}

/// El beneficio del club, si tiene uno. Los eventos a los que fui («Has
/// participado en 3 eventos…») salen de `features/events`.
class ClubParticipation {
  const ClubParticipation({this.benefit});

  final ClubBenefit? benefit;
}

class ClubHighlightDraft {
  const ClubHighlightDraft({
    required this.text,
    this.kind = ClubHighlightKind.text,
    this.pinned = false,
    this.mediaUrl,
  });

  final ClubHighlightKind kind;
  final String text;
  final bool pinned;
  final String? mediaUrl;
}
