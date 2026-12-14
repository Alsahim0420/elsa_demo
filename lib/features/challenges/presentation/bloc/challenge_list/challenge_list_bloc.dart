import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../clubs/presentation/bloc/club_search/club_search_bloc.dart'
    show ClubMore;
import '../../../../goals/domain/entities/goal.dart';
import '../../../domain/entities/challenge.dart';
import '../../../domain/entities/challenge_change.dart';
import '../../../domain/entities/challenge_query.dart';
import '../../../domain/services/challenge_period.dart';
import '../../../domain/usecases/get_challenges.dart';
import '../../../domain/usecases/watch_challenges.dart';

part 'challenge_list_event.dart';
part 'challenge_list_state.dart';

/// Lista de retos (RET-007 y 008): filtros, orden y páginas.
class ChallengeListBloc extends Bloc<ChallengeListEvent, ChallengeListState> {
  ChallengeListBloc({
    required this._getChallenges,
    required WatchChallenges watchChallenges,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const ChallengeListState()) {
    on<ChallengeListStarted>((e, emit) => _load(emit, state.filter));
    on<ChallengeListRefreshed>(
      (e, emit) => _load(emit, state.filter, keep: true),
    );
    on<ChallengeFilterChanged>((e, emit) => _load(emit, e.filter));
    on<ChallengeMoreRequested>(_onMore);
    on<_ChallengeListChanged>(_onChanged);
    _changes = watchChallenges().listen((c) {
      if (c is ChallengeUpdated) add(_ChallengeListChanged(c.challenge));
    });
  }

  final GetChallenges _getChallenges;
  final DateTime Function() _now;
  late final StreamSubscription<ChallengeChange> _changes;

  /// Sube con cada carga: lo que llegue de una anterior se descarta.
  int _request = 0;

  Future<void> _load(
    Emitter<ChallengeListState> emit,
    ChallengeFilter filter, {
    bool keep = false,
  }) async {
    final request = ++_request;
    final quiet = keep && state.status == ChallengeListStatus.ready;
    emit(
      quiet
          ? state.copyWith(refreshing: true)
          : state.copyWith(
              status: ChallengeListStatus.loading,
              filter: filter,
              all: const [],
              cursor: () => null,
              more: ClubMore.idle,
              refreshing: true,
            ),
    );
    final r = await _getChallenges(ChallengesQuery(filter));
    if (request != _request) return;
    emit(switch (r) {
      Ok(:final value) => state.copyWith(
        status: ChallengeListStatus.ready,
        all: value.items,
        cursor: () => value.nextCursor,
        sportCounts: value.sportCounts,
        more: ClubMore.idle,
        refreshing: false,
      ),
      Err() => state.copyWith(
        status: quiet ? ChallengeListStatus.ready : ChallengeListStatus.failure,
        refreshing: false,
        refreshFailedId: state.refreshFailedId + (quiet ? 1 : 0),
      ),
    });
  }

  Future<void> _onMore(
    ChallengeMoreRequested e,
    Emitter<ChallengeListState> emit,
  ) async {
    if (state.cursor == null ||
        state.more == ClubMore.loading ||
        state.refreshing) {
      return;
    }
    final request = _request;
    emit(state.copyWith(more: ClubMore.loading));
    final r = await _getChallenges(
      ChallengesQuery(state.filter, cursor: state.cursor),
    );
    if (request != _request) return;
    switch (r) {
      case Ok(:final value):
        final known = {for (final c in state.all) c.id};
        emit(
          state.copyWith(
            all: [
              ...state.all,
              for (final c in value.items)
                if (!known.contains(c.id)) c,
            ],
            cursor: () => value.nextCursor,
            more: ClubMore.idle,
          ),
        );
      case Err():
        emit(state.copyWith(more: ClubMore.failure));
    }
  }

  /// Lo que deja de cumplir el filtro se queda en la lista sin verse: si el
  /// cambio falla, vuelve a su sitio. Lo nuevo que lo cumple va primero.
  void _onChanged(_ChallengeListChanged e, Emitter<ChallengeListState> emit) {
    if (state.status != ChallengeListStatus.ready) return;
    final c = e.challenge;
    final known = state.all.any((x) => x.id == c.id);
    // Sin filtro, uno que no está puede venir en otra página.
    final fits =
        (state.filter.view == ChallengeView.mine || state.cursor == null) &&
        state.fits(c, _now());
    if (!known && !fits) return;
    emit(
      state.copyWith(
        all: [if (!known) c, for (final x in state.all) x.id == c.id ? c : x],
      ),
    );
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
