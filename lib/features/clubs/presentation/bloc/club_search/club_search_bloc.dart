import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/club.dart';
import '../../../domain/entities/club_change.dart';
import '../../../domain/usecases/search_clubs.dart';
import '../../../domain/usecases/watch_clubs.dart';

part 'club_search_event.dart';
part 'club_search_state.dart';

/// «Buscar clubes» (propuesto): texto, deporte y páginas. Espera [debounce]
/// tras la última letra; una respuesta vieja nunca pisa a la nueva.
class ClubSearchBloc extends Bloc<ClubSearchEvent, ClubSearchState> {
  ClubSearchBloc({
    required this._search,
    required WatchClubs watchClubs,
    this.debounce = const Duration(milliseconds: 350),
  }) : super(const ClubSearchState()) {
    on<ClubSearchStarted>((e, emit) => _load(emit));
    on<ClubSearchQueryChanged>(_onQuery);
    on<ClubSearchSportChanged>((e, emit) async {
      if (e.sport == state.sport) return;
      emit(state.copyWith(sport: () => e.sport));
      await _load(emit);
    });
    on<ClubSearchMoreRequested>(_onMore);
    on<_ClubSearchChanged>((e, emit) {
      switch (e.change) {
        case ClubUpdated(:final club):
          emit(
            state.copyWith(
              clubs: [for (final c in state.clubs) c.id == club.id ? club : c],
            ),
          );
        case ClubRemoved(:final clubId):
          emit(
            state.copyWith(
              clubs: [...state.clubs.where((c) => c.id != clubId)],
            ),
          );
        default:
          break;
      }
    });
    _changes = watchClubs().listen((c) => add(_ClubSearchChanged(c)));
  }

  final SearchClubs _search;
  final Duration debounce;
  late final StreamSubscription<ClubChange> _changes;
  int _request = 0;

  Future<void> _onQuery(
    ClubSearchQueryChanged e,
    Emitter<ClubSearchState> emit,
  ) async {
    if (e.query.trim() == state.query.trim()) return;
    emit(state.copyWith(query: e.query));
    final request = ++_request;
    await Future<void>.delayed(debounce);
    if (request == _request && !isClosed) await _load(emit);
  }

  Future<void> _load(Emitter<ClubSearchState> emit) async {
    final request = ++_request;
    emit(state.copyWith(status: ClubSearchStatus.loading, more: ClubMore.idle));
    final r = await _search(ClubQuery(text: state.query, sport: state.sport));
    if (request != _request) return;
    emit(switch (r) {
      Ok(:final value) => state.copyWith(
        status: ClubSearchStatus.ready,
        clubs: value.items,
        cursor: () => value.nextCursor,
      ),
      Err() => state.copyWith(status: ClubSearchStatus.failure),
    });
  }

  Future<void> _onMore(
    ClubSearchMoreRequested e,
    Emitter<ClubSearchState> emit,
  ) async {
    if (state.status != ClubSearchStatus.ready ||
        !state.hasMore ||
        state.more == ClubMore.loading) {
      return;
    }
    final request = _request;
    emit(state.copyWith(more: ClubMore.loading));
    final r = await _search(
      ClubQuery(text: state.query, sport: state.sport, cursor: state.cursor),
    );
    if (request != _request) return;
    switch (r) {
      case Ok(:final value):
        final known = {for (final c in state.clubs) c.id};
        emit(
          state.copyWith(
            clubs: [
              ...state.clubs,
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

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
