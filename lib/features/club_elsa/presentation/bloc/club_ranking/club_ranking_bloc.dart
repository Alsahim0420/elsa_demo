import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/club_elsa.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../club_status.dart';

part 'club_ranking_event.dart';
part 'club_ranking_state.dart';

/// Ranking del Club (CLB-013). Freemium ve los 3 primeros y su fila; Pro
/// todo, de 10 en 10. Si cambia el plan, se recarga.
class ClubRankingBloc extends Bloc<ClubRankingEvent, ClubRankingState> {
  ClubRankingBloc({required this._getRanking, required ClubPlan plan})
    : super(const ClubRankingState()) {
    on<ClubRankingStarted>(_onStarted);
    on<ClubRankingMoreRequested>(_onMore);
    _plan = plan.watch().distinct().skip(1).listen((_) {
      add(const ClubRankingStarted());
    });
  }

  final GetClubRanking _getRanking;
  late final StreamSubscription<bool> _plan;

  Future<void> _onStarted(
    ClubRankingStarted e,
    Emitter<ClubRankingState> emit,
  ) async {
    emit(state.copyWith(status: ClubStatus.loading));
    final r = await _getRanking(null);
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: ClubStatus.ready,
            entries: value.entries,
            me: () => value.me,
            limited: value.limited,
            nextCursor: () => value.nextCursor,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: ClubStatus.failure,
            failure: () => failureTypeOf(failure),
          ),
        );
    }
  }

  Future<void> _onMore(
    ClubRankingMoreRequested e,
    Emitter<ClubRankingState> emit,
  ) async {
    final cursor = state.nextCursor;
    if (cursor == null || state.limited || state.loadingMore) return;
    emit(state.copyWith(loadingMore: true));
    final r = await _getRanking(cursor);
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            loadingMore: false,
            entries: [...state.entries, ...value.entries],
            nextCursor: () => value.nextCursor,
          ),
        );
      case Err():
        emit(state.copyWith(loadingMore: false));
    }
  }

  @override
  Future<void> close() async {
    await _plan.cancel();
    return super.close();
  }
}
