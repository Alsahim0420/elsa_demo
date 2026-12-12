part of 'club_search_bloc.dart';

enum ClubSearchStatus { loading, ready, failure }

/// La página siguiente.
enum ClubMore { idle, loading, failure }

final class ClubSearchState {
  const ClubSearchState({
    this.status = ClubSearchStatus.loading,
    this.query = '',
    this.sport,
    this.clubs = const [],
    this.cursor,
    this.more = ClubMore.idle,
  });

  final ClubSearchStatus status;
  final String query;
  final ClubSport? sport;
  final List<Club> clubs;
  final String? cursor;
  final ClubMore more;

  bool get hasMore => cursor != null;

  ClubSearchState copyWith({
    ClubSearchStatus? status,
    String? query,
    ClubSport? Function()? sport,
    List<Club>? clubs,
    String? Function()? cursor,
    ClubMore? more,
  }) => ClubSearchState(
    status: status ?? this.status,
    query: query ?? this.query,
    sport: sport != null ? sport() : this.sport,
    clubs: clubs ?? this.clubs,
    cursor: cursor != null ? cursor() : this.cursor,
    more: more ?? this.more,
  );
}
