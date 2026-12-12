part of 'club_search_bloc.dart';

sealed class ClubSearchEvent {
  const ClubSearchEvent();
}

/// Abrir, o «Reintentar».
final class ClubSearchStarted extends ClubSearchEvent {
  const ClubSearchStarted();
}

final class ClubSearchQueryChanged extends ClubSearchEvent {
  const ClubSearchQueryChanged(this.query);
  final String query;
}

/// `null`: todos los deportes.
final class ClubSearchSportChanged extends ClubSearchEvent {
  const ClubSearchSportChanged(this.sport);
  final ClubSport? sport;
}

final class ClubSearchMoreRequested extends ClubSearchEvent {
  const ClubSearchMoreRequested();
}

final class _ClubSearchChanged extends ClubSearchEvent {
  const _ClubSearchChanged(this.change);
  final ClubChange change;
}
