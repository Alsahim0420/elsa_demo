part of 'my_clubs_bloc.dart';

sealed class MyClubsEvent {
  const MyClubsEvent();
}

/// Abrir, o «Reintentar».
final class MyClubsStarted extends MyClubsEvent {
  const MyClubsStarted();
}

/// Deslizar para refrescar: deja a la vista lo que hay.
final class MyClubsRefreshed extends MyClubsEvent {
  const MyClubsRefreshed();
}

final class _MyClubsChanged extends MyClubsEvent {
  const _MyClubsChanged(this.change);
  final ClubChange change;
}

final class _MyChallengesChanged extends MyClubsEvent {
  const _MyChallengesChanged(this.change);
  final ChallengeChange change;
}
