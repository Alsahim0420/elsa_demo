import '../../../../core/l10n/app_strings.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/services/notification_grouping.dart';
import '../bloc/notifications_inbox/notifications_inbox_bloc.dart';

/// Textos de cada tipo de notificación con sus datos.
extension NotificationTexts on AppStrings {
  String notificationTitle(AppNotification n) {
    final actor = n.actor?.name ?? '';
    final name = n.target.name;
    final club = n.clubName ?? '';
    return switch (n.type) {
      NotificationType.postLiked => notifyPostLiked(actor, n.othersCount),
      NotificationType.postCommented => notifyPostCommented(actor),
      NotificationType.newFollower => notifyNewFollower(actor),
      NotificationType.clubJoinRequest => notifyClubJoinRequestTitle,
      NotificationType.clubRequestAccepted => notifyClubRequestAccepted(name),
      NotificationType.clubRoleChanged => notifyClubRoleChanged(
        name,
        admin: n.admin,
      ),
      NotificationType.clubMessage => notifyClubMessage(actor, name),
      NotificationType.clubEventCreated => notifyClubEventCreatedTitle(club),
      NotificationType.eventInvite => notifyEventInvite(actor),
      NotificationType.eventRegistered => notifyEventRegistered,
      NotificationType.eventWaitlistPromoted => notifyEventWaitlistPromoted,
      NotificationType.eventCancelled => notifyEventCancelled(name),
      NotificationType.eventReminder => notifyEventReminder(name),
      NotificationType.challengeStarted => notifyChallengeStarted(name),
      NotificationType.challengeEndingSoon => notifyChallengeEndingSoon(name),
      NotificationType.challengeGoalReached => notifyChallengeGoalReached(name),
      NotificationType.clubChallengeCreated => notifyClubChallengeCreated(club),
      NotificationType.sessionToday => notifySessionToday(name),
      NotificationType.coachMessage => notifyCoachMessage,
      NotificationType.proTrialEnding => notifyProTrialEnding,
      NotificationType.proPaymentConfirmed => notifyProPaymentConfirmed,
      NotificationType.proRenewalFailed => notifyProRenewalFailed,
      NotificationType.clubPointsExpiring => notifyClubPointsExpiring,
      NotificationType.clubLevelUp => notifyClubLevelUp,
      NotificationType.clubOrderShipped => notifyClubOrderShipped,
      NotificationType.clubReturnApproved => notifyClubReturnApproved,
    };
  }

  String? notificationBody(AppNotification n, DateTime now) {
    if (!n.target.available) return notificationUnavailable;
    final name = n.target.name;
    final at = n.eventAt;
    return switch (n.type) {
      NotificationType.postLiked ||
      NotificationType.newFollower ||
      NotificationType.clubRequestAccepted ||
      NotificationType.clubRoleChanged ||
      NotificationType.challengeStarted ||
      NotificationType.challengeGoalReached => null,
      NotificationType.postCommented ||
      NotificationType.clubMessage ||
      NotificationType.coachMessage => n.preview,
      NotificationType.clubJoinRequest => notifyClubJoinRequest(
        n.actor?.name ?? '',
        name,
      ),
      NotificationType.clubEventCreated => notifyClubEventCreated(
        n.clubName ?? '',
        name,
        at,
      ),
      NotificationType.eventInvite ||
      NotificationType.eventRegistered => notifyEventLine(name, at),
      NotificationType.eventWaitlistPromoted => notifyEventWaitlistPromotedBody(
        name,
      ),
      NotificationType.eventCancelled => notifyEventCancelledBody,
      NotificationType.eventReminder =>
        at == null ? null : notifyEventReminderBody(at),
      NotificationType.challengeEndingSoon =>
        at == null ? null : notifyDaysLeft(_daysBetween(now, at)),
      NotificationType.clubChallengeCreated => name,
      NotificationType.sessionToday => notifySessionTodayBody,
      NotificationType.proTrialEnding =>
        at == null ? null : notifyDaysLeft(_daysBetween(now, at)),
      NotificationType.proPaymentConfirmed => notifyProPaymentConfirmedBody,
      NotificationType.proRenewalFailed => notifyProRenewalFailedBody,
      NotificationType.clubPointsExpiring => notifyClubPointsExpiringBody,
      NotificationType.clubLevelUp => notifyClubLevelUpBody,
      NotificationType.clubOrderShipped => notifyClubOrderShippedBody,
      NotificationType.clubReturnApproved => notifyClubReturnApprovedBody,
    };
  }

  static int _daysBetween(DateTime from, DateTime to) => DateTime(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime(from.year, from.month, from.day)).inDays;

  String notificationAge(AppNotification n, DateTime now) {
    final a = NotificationGrouping.age(n.createdAt, now);
    return switch (a.unit) {
      AgeUnit.now => notificationAgeNow,
      AgeUnit.minutes => notificationAgeMinutes(a.value),
      AgeUnit.hours => notificationAgeHours(a.value),
      AgeUnit.days => notificationAgeDays(a.value),
      AgeUnit.date => notificationAgeDate(n.createdAt.toLocal()),
    };
  }

  String notificationDay(NotificationDay d) => switch (d) {
    NotificationDay.today => notificationsToday,
    NotificationDay.yesterday => notificationsYesterday,
    NotificationDay.thisWeek => notificationsThisWeek,
    NotificationDay.earlier => notificationsEarlier,
  };

  /// «Aceptada» o «Rechazada» tras responder.
  String? notificationStatus(AppNotification n) => switch (n.action?.state) {
    NotificationActionState.accepted => notificationAccepted,
    NotificationActionState.declined => notificationDeclined,
    _ => null,
  };

  String inboxNotice(InboxNotice n) => switch (n) {
    InboxNotice.deleted => notificationDeleted,
    InboxNotice.deleteFailed => notificationsDeleteFailed,
    InboxNotice.markAllFailed => notificationsMarkAllFailed,
    InboxNotice.actionFailed => notificationsActionFailed,
    InboxNotice.readFailed => notificationsReadFailed,
  };
}
