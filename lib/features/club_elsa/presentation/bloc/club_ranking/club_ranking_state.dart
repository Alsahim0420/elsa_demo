part of 'club_ranking_bloc.dart';

final class ClubRankingState {
  const ClubRankingState({
    this.status = ClubStatus.initial,
    this.entries = const [],
    this.me,
    this.limited = false,
    this.nextCursor,
    this.loadingMore = false,
    this.failure,
  });

  final ClubStatus status;
  final List<RankingEntry> entries;
  final RankingEntry? me;

  /// Freemium: solo los 3 primeros.
  final bool limited;
  final String? nextCursor;
  final bool loadingMore;
  final ClubElsaFailureType? failure;

  bool get isEmpty => status == ClubStatus.ready && entries.isEmpty;

  /// Mi fila ya está en la lista: no se repite abajo.
  bool get meInList => entries.any((e) => e.isMe);

  ClubRankingState copyWith({
    ClubStatus? status,
    List<RankingEntry>? entries,
    RankingEntry? Function()? me,
    bool? limited,
    String? Function()? nextCursor,
    bool? loadingMore,
    ClubElsaFailureType? Function()? failure,
  }) => ClubRankingState(
    status: status ?? this.status,
    entries: entries ?? this.entries,
    me: me != null ? me() : this.me,
    limited: limited ?? this.limited,
    nextCursor: nextCursor != null ? nextCursor() : this.nextCursor,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: failure != null ? failure() : this.failure,
  );
}
