part of 'club_actions_bloc.dart';

sealed class ClubActionsEvent {
  const ClubActionsEvent();
}

/// «Unirme» o «Solicitar».
final class ClubJoinRequested extends ClubActionsEvent {
  const ClubJoinRequested(this.club);
  final Club club;
}

/// «Quiero ser Premium» al llegar al límite de clubes: lo activa y entra.
final class ClubPremiumAccepted extends ClubActionsEvent {
  const ClubPremiumAccepted(this.club);
  final Club club;
}

final class ClubRequestCancelled extends ClubActionsEvent {
  const ClubRequestCancelled(this.club);
  final Club club;
}

/// Salir, ya confirmado.
final class ClubLeft extends ClubActionsEvent {
  const ClubLeft(this.club);
  final Club club;
}

final class ClubDeleted extends ClubActionsEvent {
  const ClubDeleted(this.club);
  final Club club;
}

final class ClubRoleChanged extends ClubActionsEvent {
  const ClubRoleChanged(this.club, this.member, this.role);
  final Club club;
  final ClubMember member;
  final ClubRole role;
}

final class ClubMemberRemoved extends ClubActionsEvent {
  const ClubMemberRemoved(this.club, this.member);
  final Club club;
  final ClubMember member;
}

final class ClubRequestAnswered extends ClubActionsEvent {
  const ClubRequestAnswered(this.club, this.request, {required this.accept});
  final Club club;
  final JoinRequest request;
  final bool accept;
}

final class ClubInviteRequested extends ClubActionsEvent {
  const ClubInviteRequested(this.club);
  final Club club;
}

/// «Voy» o «No voy».
final class ClubEventAnswered extends ClubActionsEvent {
  const ClubEventAnswered(this.event, this.value);
  final ClubEvent event;
  final ClubAttendance value;
}

/// «Participar».
final class ClubChallengeJoined extends ClubActionsEvent {
  const ClubChallengeJoined(this.challenge);
  final ClubChallenge challenge;
}
