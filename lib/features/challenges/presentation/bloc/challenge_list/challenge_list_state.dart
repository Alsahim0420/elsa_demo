part of 'challenge_list_bloc.dart';

enum ChallengeListStatus { loading, ready, failure }

final class ChallengeListState {
  const ChallengeListState({
    this.status = ChallengeListStatus.loading,
    this.filter = const ChallengeFilter(),
    this.all = const [],
    this.cursor,
    this.more = ClubMore.idle,
    this.sportCounts = const {},
    this.refreshing = false,
    this.refreshFailedId = 0,
  });

  final ChallengeListStatus status;
  final ChallengeFilter filter;

  /// Con los que ya no cumplen el filtro (ver [visible]).
  final List<Challenge> all;
  final String? cursor;
  final ClubMore more;

  /// «Ciclismo (13)» de la hoja «Deporte».
  final Map<GoalSport, int> sportCounts;
  final bool refreshing;

  /// Sube cada vez que un refresco falla.
  final int refreshFailedId;

  bool fits(Challenge c, DateTime now) =>
      c.matches(filter.view, now) &&
      (filter.sports.isEmpty || filter.sports.contains(c.sport)) &&
      (filter.metrics.isEmpty || filter.metrics.contains(c.goal.metric));

  List<Challenge> visible(DateTime now) => [...all.where((c) => fits(c, now))];

  ChallengeListState copyWith({
    ChallengeListStatus? status,
    ChallengeFilter? filter,
    List<Challenge>? all,
    String? Function()? cursor,
    ClubMore? more,
    Map<GoalSport, int>? sportCounts,
    bool? refreshing,
    int? refreshFailedId,
  }) => ChallengeListState(
    status: status ?? this.status,
    filter: filter ?? this.filter,
    all: all ?? this.all,
    cursor: cursor != null ? cursor() : this.cursor,
    more: more ?? this.more,
    sportCounts: sportCounts ?? this.sportCounts,
    refreshing: refreshing ?? this.refreshing,
    refreshFailedId: refreshFailedId ?? this.refreshFailedId,
  );
}
