part of 'points_history_bloc.dart';

final class PointsHistoryState {
  const PointsHistoryState({
    this.status = ClubStatus.initial,
    this.filter = MovementFilter.all,
    this.items = const [],
    this.nextCursor,
    this.loadingMore = false,
    this.moreFailed = false,
    this.balance,
    this.failure,
  });

  final ClubStatus status;
  final MovementFilter filter;
  final List<PointMovement> items;
  final String? nextCursor;
  final bool loadingMore;
  final bool moreFailed;

  /// Para los lotes por vencer y el pie «Saldo para gastar».
  final ClubBalance? balance;
  final ClubElsaFailureType? failure;

  bool get hasMore => nextCursor != null;

  PointsHistoryState copyWith({
    ClubStatus? status,
    MovementFilter? filter,
    List<PointMovement>? items,
    String? Function()? nextCursor,
    bool? loadingMore,
    bool? moreFailed,
    ClubBalance? Function()? balance,
    ClubElsaFailureType? Function()? failure,
  }) => PointsHistoryState(
    status: status ?? this.status,
    filter: filter ?? this.filter,
    items: items ?? this.items,
    nextCursor: nextCursor != null ? nextCursor() : this.nextCursor,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailed: moreFailed ?? this.moreFailed,
    balance: balance != null ? balance() : this.balance,
    failure: failure != null ? failure() : this.failure,
  );
}
