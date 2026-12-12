part of 'club_members_bloc.dart';

sealed class ClubMembersEvent {
  const ClubMembersEvent();
}

/// Abrir, o «Reintentar».
final class ClubMembersStarted extends ClubMembersEvent {
  const ClubMembersStarted(this.clubId);
  final String clubId;
}

final class ClubMembersQueryChanged extends ClubMembersEvent {
  const ClubMembersQueryChanged(this.query);
  final String query;
}

final class ClubMembersMoreRequested extends ClubMembersEvent {
  const ClubMembersMoreRequested();
}

final class _ClubMembersChanged extends ClubMembersEvent {
  const _ClubMembersChanged(this.change);
  final ClubChange change;
}
