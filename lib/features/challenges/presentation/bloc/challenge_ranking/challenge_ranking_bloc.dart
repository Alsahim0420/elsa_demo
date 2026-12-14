import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../clubs/presentation/bloc/club_search/club_search_bloc.dart'
    show ClubMore;
import '../../../../goals/domain/usecases/start_premium.dart';
import '../../../domain/entities/challenge_change.dart';
import '../../../domain/entities/challenge_ranking.dart';
import '../../../domain/usecases/get_challenge_ranking.dart';
import '../../../domain/usecases/watch_challenges.dart';

part 'challenge_ranking_event.dart';
part 'challenge_ranking_state.dart';

/// Ranking por páginas (RET-009). Se vuelve a pedir, sin quitar lo que se
/// ve, cuando entro, salgo o sumo.
class ChallengeRankingBloc
    extends Bloc<ChallengeRankingEvent, ChallengeRankingState> {
  ChallengeRankingBloc({
    required this._getRanking,
    required this._startPremium,
    required WatchChallenges watchChallenges,
  }) : super(const ChallengeRankingState()) {
    on<ChallengeRankingStarted>((e, emit) {
      emit(ChallengeRankingState(challengeId: e.challengeId));
      return _load(emit);
    });
    on<ChallengeRankingMoreRequested>(_onMore);
    on<ChallengePremiumAccepted>((e, emit) async {
      if (await _startPremium(const NoParams()) is Ok) await _load(emit);
    });
    on<_ChallengeRankingChanged>((e, emit) => _load(emit));
    _changes = watchChallenges().listen((c) {
      if (c case ChallengeRankingChanged(:final challengeId)
          when challengeId == state.challengeId) {
        add(const _ChallengeRankingChanged());
      }
    });
  }

  final GetChallengeRanking _getRanking;
  final StartPremium _startPremium;
  late final StreamSubscription<ChallengeChange> _changes;

  /// Sube con cada carga: lo que llegue de una anterior se descarta.
  int _request = 0;

  Future<void> _load(Emitter<ChallengeRankingState> emit) async {
    final request = ++_request;
    final quiet = state.status == ChallengeRankingStatus.ready;
    if (!quiet) {
      emit(state.copyWith(status: ChallengeRankingStatus.loading));
    }
    final r = await _getRanking(RankingQuery(state.challengeId));
    if (request != _request) return;
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: ChallengeRankingStatus.ready,
            rows: value.rows,
            cursor: () => value.nextCursor,
            mine: () => value.mine,
            limited: value.limited,
            more: ClubMore.idle,
          ),
        );
      case Err():
        // Con algo a la vista, un fallo al actualizar no lo tapa.
        if (!quiet) {
          emit(state.copyWith(status: ChallengeRankingStatus.failure));
        }
    }
  }

  Future<void> _onMore(
    ChallengeRankingMoreRequested e,
    Emitter<ChallengeRankingState> emit,
  ) async {
    if (state.cursor == null || state.more == ClubMore.loading) return;
    final request = _request;
    emit(state.copyWith(more: ClubMore.loading));
    final r = await _getRanking(
      RankingQuery(state.challengeId, cursor: state.cursor),
    );
    if (request != _request) return;
    emit(switch (r) {
      Ok(:final value) => state.copyWith(
        rows: [...state.rows, ...value.rows],
        cursor: () => value.nextCursor,
        mine: () => value.mine,
        more: ClubMore.idle,
      ),
      Err() => state.copyWith(more: ClubMore.failure),
    });
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
