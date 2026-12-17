import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../coach/domain/entities/coach_agent.dart';
import '../../domain/entities/notification_destination.dart';

/// Ruta de `AppRoutes` con sus argumentos para un destino del dominio.
class NotificationRoute {
  const NotificationRoute(
    this.name, {
    this.arguments,
    this.replaceAll = false,
    this.unavailable = false,
  });

  final String name;
  final Object? arguments;

  /// Las secciones son pestañas de Inicio: se abre Inicio en esa pestaña.
  final bool replaceAll;

  /// Avisar «Este contenido ya no está disponible».
  final bool unavailable;
}

NotificationRoute notificationRoute(NotificationDestination d) => switch (d) {
  OpenPost(:final postId, :final focusComment) => NotificationRoute(
    AppRoutes.post,
    arguments: PostArgs(postId, focusComment: focusComment),
  ),
  OpenAthlete(:final athleteId) => NotificationRoute(
    AppRoutes.athlete,
    arguments: AthleteArgs(athleteId),
  ),
  OpenClub(:final clubId, :final name) => NotificationRoute(
    AppRoutes.club,
    arguments: ClubArgs(clubId, name: name),
  ),
  OpenClubChat(:final clubId, :final name) => NotificationRoute(
    AppRoutes.clubChat,
    arguments: ClubArgs(clubId, name: name),
  ),
  OpenEvent(:final eventId) => NotificationRoute(
    AppRoutes.event,
    arguments: EventArgs(eventId),
  ),
  OpenChallenge(:final challengeId) => NotificationRoute(
    AppRoutes.challenge,
    arguments: ChallengeArgs(challengeId),
  ),
  OpenSession(:final sessionId) => NotificationRoute(
    AppRoutes.session,
    arguments: SessionArgs(sessionId),
  ),
  OpenCoach(:final agentId) => NotificationRoute(
    AppRoutes.coachChat,
    arguments: CoachChatArgs(agentId: agentId, origin: CoachOrigin.home),
  ),
  OpenMyPlan() => const NotificationRoute(AppRoutes.myPlan),
  OpenClubPoints() => const NotificationRoute(
    AppRoutes.clubPoints,
    arguments: ClubPointsArgs(expiring: true),
  ),
  OpenClubBenefits() => const NotificationRoute(AppRoutes.clubBenefits),
  OpenOrder(:final orderId) => NotificationRoute(
    AppRoutes.order,
    arguments: OrderArgs(orderId),
  ),
  OpenSection(:final section, :final unavailable) => NotificationRoute(
    AppRoutes.home,
    arguments: _homeArgs(section),
    replaceAll: true,
    unavailable: unavailable,
  ),
};

HomeArgs _homeArgs(AppSection s) => switch (s) {
  AppSection.home => const HomeArgs(),
  AppSection.training => const HomeArgs(tab: HomeTab.training),
  AppSection.coach => const HomeArgs(tab: HomeTab.coach),
  AppSection.communityClubs => const HomeArgs(
    tab: HomeTab.community,
    communitySection: CommunitySection.clubs,
  ),
  AppSection.communityChallenges => const HomeArgs(
    tab: HomeTab.community,
    communitySection: CommunitySection.challenges,
  ),
  AppSection.communityEvents => const HomeArgs(
    tab: HomeTab.community,
    communitySection: CommunitySection.events,
  ),
};

/// Abre el destino con el `Navigator` principal.
void openNotificationDestination(
  NavigatorState navigator,
  NotificationDestination d,
) {
  final r = notificationRoute(d);
  if (r.unavailable) {
    final overlay = navigator.overlay;
    if (overlay != null) {
      showElsaToast(
        overlay.context,
        message: overlay.context.strings.notificationUnavailable,
        status: ElsaStatus.info,
      );
    }
  }
  if (r.replaceAll) {
    navigator.pushNamedAndRemoveUntil(
      r.name,
      (_) => false,
      arguments: r.arguments,
    );
  } else {
    navigator.pushNamed(r.name, arguments: r.arguments);
  }
}
