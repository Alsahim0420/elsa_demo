part of 'my_clubs_bloc.dart';

enum MyClubsStatus { loading, ready, failure }

final class MyClubsState {
  const MyClubsState({
    this.status = MyClubsStatus.loading,
    this.all = const [],
    this.allSuggested = const [],
    this.challenge,
    this.refreshing = false,
    this.refreshFailedId = 0,
  });

  final MyClubsStatus status;

  /// Con los que acabo de dejar (ver [mine]).
  final List<Club> all;

  /// Con los que acabo de entrar (ver [suggested]).
  final List<Club> allSuggested;
  final ClubChallenge? challenge;
  final bool refreshing;

  /// Sube cada vez que un refresco falla.
  final int refreshFailedId;

  List<Club> get mine => [...all.where((c) => c.isMember)];
  List<Club> get suggested => [...allSuggested.where((c) => !c.isMember)];

  /// El reto en el que participo, si sigo en su club.
  ClubChallenge? get activeChallenge {
    final c = challenge;
    return c != null && mine.any((club) => club.id == c.clubId) ? c : null;
  }

  MyClubsState copyWith({
    MyClubsStatus? status,
    List<Club>? all,
    List<Club>? allSuggested,
    ClubChallenge? Function()? challenge,
    bool? refreshing,
    int? refreshFailedId,
  }) => MyClubsState(
    status: status ?? this.status,
    all: all ?? this.all,
    allSuggested: allSuggested ?? this.allSuggested,
    challenge: challenge != null ? challenge() : this.challenge,
    refreshing: refreshing ?? this.refreshing,
    refreshFailedId: refreshFailedId ?? this.refreshFailedId,
  );
}
