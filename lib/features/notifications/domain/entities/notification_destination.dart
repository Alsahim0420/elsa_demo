/// Secciones de la app a las que se vuelve cuando el contenido ya no está.
enum AppSection {
  home,
  training,
  coach,
  communityClubs,
  communityChallenges,
  communityEvents,
}

/// A dónde lleva tocar una notificación. Presentación lo traduce a una ruta
/// de `AppRoutes` con sus argumentos.
sealed class NotificationDestination {
  const NotificationDestination();
}

final class OpenPost extends NotificationDestination {
  const OpenPost(this.postId, {this.focusComment = false});
  final String postId;
  final bool focusComment;
}

final class OpenAthlete extends NotificationDestination {
  const OpenAthlete(this.athleteId);
  final String athleteId;
}

final class OpenClub extends NotificationDestination {
  const OpenClub(this.clubId, {this.name = ''});
  final String clubId;
  final String name;
}

final class OpenClubChat extends NotificationDestination {
  const OpenClubChat(this.clubId, {this.name = ''});
  final String clubId;
  final String name;
}

final class OpenEvent extends NotificationDestination {
  const OpenEvent(this.eventId);
  final String eventId;
}

final class OpenChallenge extends NotificationDestination {
  const OpenChallenge(this.challengeId);
  final String challengeId;
}

final class OpenSession extends NotificationDestination {
  const OpenSession(this.sessionId);
  final String sessionId;
}

final class OpenCoach extends NotificationDestination {
  const OpenCoach(this.agentId);
  final String agentId;
}

/// «Mi plan» (avisos de la suscripción).
final class OpenMyPlan extends NotificationDestination {
  const OpenMyPlan();
}

/// Club ELSA · puntos por vencer.
final class OpenClubPoints extends NotificationDestination {
  const OpenClubPoints();
}

/// Club ELSA · beneficios de nivel.
final class OpenClubBenefits extends NotificationDestination {
  const OpenClubBenefits();
}

/// Un pedido de la tienda.
final class OpenOrder extends NotificationDestination {
  const OpenOrder(this.orderId);
  final String orderId;
}

/// Respaldo: la sección de la app. Con [unavailable] se avisa «Este
/// contenido ya no está disponible».
final class OpenSection extends NotificationDestination {
  const OpenSection(this.section, {this.unavailable = false});
  final AppSection section;
  final bool unavailable;
}
