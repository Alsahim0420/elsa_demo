import '../entities/app_notification.dart';
import '../entities/notification_destination.dart';

/// Qué hacer con una notificación tocada al abrir la app.
sealed class LaunchDecision {
  const LaunchDecision();
}

/// Con sesión: ir ya.
final class GoNow extends LaunchDecision {
  const GoNow(this.destination);
  final NotificationDestination destination;
}

/// Sin sesión: guardar el destino y llevar ahí después de entrar.
final class GoAfterSignIn extends LaunchDecision {
  const GoAfterSignIn(this.destination);
  final NotificationDestination destination;
}

/// Tipo + datos → destino. Puro: el backend debe mandar lo mismo.
abstract final class NotificationRouter {
  static NotificationDestination resolve(AppNotification n) {
    final t = n.target;
    if (!t.available) {
      return OpenSection(fallback(n.category), unavailable: true);
    }
    return switch (t.kind) {
      NotificationTargetKind.post => OpenPost(
        t.id,
        focusComment: n.type == NotificationType.postCommented,
      ),
      NotificationTargetKind.athlete => OpenAthlete(t.id),
      NotificationTargetKind.club => OpenClub(t.id, name: t.name),
      NotificationTargetKind.clubChat => OpenClubChat(t.id, name: t.name),
      NotificationTargetKind.event => OpenEvent(t.id),
      NotificationTargetKind.challenge => OpenChallenge(t.id),
      NotificationTargetKind.session => OpenSession(t.id),
      NotificationTargetKind.coach => OpenCoach(t.id),
      NotificationTargetKind.plan => const OpenMyPlan(),
      NotificationTargetKind.clubPoints => const OpenClubPoints(),
      NotificationTargetKind.clubBenefits => const OpenClubBenefits(),
      NotificationTargetKind.order => OpenOrder(t.id),
    };
  }

  /// La sección de cada categoría cuando el contenido ya no está.
  static AppSection fallback(NotificationCategory c) => switch (c) {
    NotificationCategory.social => AppSection.home,
    NotificationCategory.clubs => AppSection.communityClubs,
    NotificationCategory.events => AppSection.communityEvents,
    NotificationCategory.challenges => AppSection.communityChallenges,
    NotificationCategory.training => AppSection.training,
    NotificationCategory.coach => AppSection.coach,
    NotificationCategory.account => AppSection.home,
  };

  /// Al tocar un push o un recordatorio: sin sesión, se guarda el destino.
  static LaunchDecision forLaunch(AppNotification n, {required bool signedIn}) {
    final d = resolve(n);
    return signedIn ? GoNow(d) : GoAfterSignIn(d);
  }
}
