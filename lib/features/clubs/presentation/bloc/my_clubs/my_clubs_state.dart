part of 'my_clubs_bloc.dart';

enum MyClubsStatus { loading, ready, failure }

final class MyClubsState {
  const MyClubsState({
    this.status = MyClubsStatus.loading,
    this.all = const [],
    this.allSuggested = const [],
    this.challenges = const [],
    this.refreshing = false,
    this.refreshFailedId = 0,
  });

  final MyClubsStatus status;

  /// Con los que acabo de dejar (ver [mine]).
  final List<Club> all;

  /// Con los que acabo de entrar (ver [suggested]).
  final List<Club> allSuggested;

  /// Retos en curso en los que participo.
  final List<Challenge> challenges;
  final bool refreshing;

  /// Sube cada vez que un refresco falla.
  final int refreshFailedId;

  List<Club> get mine => [...all.where((c) => c.isMember)];
  List<Club> get suggested => [...allSuggested.where((c) => !c.isMember)];

  /// El reto de Inicio (CLUB-021): el de uno de mis clubes; si no hay, uno
  /// que me falte por cumplir (propuesto).
  Challenge? get activeChallenge {
    final ids = {for (final c in mine) c.id};
    final open = [
      ...challenges.where((c) => c.club == null || ids.contains(c.club!.id)),
    ];
    return open.where((c) => c.club != null).firstOrNull ??
        open.where((c) => !c.isReached).firstOrNull ??
        open.firstOrNull;
  }

  MyClubsState copyWith({
    MyClubsStatus? status,
    List<Club>? all,
    List<Club>? allSuggested,
    List<Challenge>? challenges,
    bool? refreshing,
    int? refreshFailedId,
  }) => MyClubsState(
    status: status ?? this.status,
    all: all ?? this.all,
    allSuggested: allSuggested ?? this.allSuggested,
    challenges: challenges ?? this.challenges,
    refreshing: refreshing ?? this.refreshing,
    refreshFailedId: refreshFailedId ?? this.refreshFailedId,
  );
}
