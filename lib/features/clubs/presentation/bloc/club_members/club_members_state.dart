part of 'club_members_bloc.dart';

enum ClubMembersStatus { loading, ready, failure }

final class ClubMembersState {
  const ClubMembersState({
    this.status = ClubMembersStatus.loading,
    this.clubId = '',
    this.club,
    this.query = '',
    this.members = const [],
    this.removed = const {},
    this.cursor,
    this.more = ClubMore.idle,
  });

  final ClubMembersStatus status;
  final String clubId;

  /// Para los permisos.
  final Club? club;
  final String query;
  final List<ClubMember> members;

  /// Expulsados hace un momento (vuelven si el envío falla).
  final Set<String> removed;
  final String? cursor;
  final ClubMore more;

  bool get hasMore => cursor != null;

  ClubMembersState copyWith({
    ClubMembersStatus? status,
    String? clubId,
    Club? club,
    String? query,
    List<ClubMember>? members,
    Set<String>? removed,
    String? Function()? cursor,
    ClubMore? more,
  }) => ClubMembersState(
    status: status ?? this.status,
    clubId: clubId ?? this.clubId,
    club: club ?? this.club,
    query: query ?? this.query,
    members: members ?? this.members,
    removed: removed ?? this.removed,
    cursor: cursor != null ? cursor() : this.cursor,
    more: more ?? this.more,
  );
}
