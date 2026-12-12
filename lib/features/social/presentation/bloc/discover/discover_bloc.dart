import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/athlete.dart';
import '../../../domain/entities/social_change.dart';
import '../../../domain/usecases/find_athletes.dart';
import '../../../domain/usecases/watch_social.dart';

part 'discover_event.dart';
part 'discover_state.dart';

/// «Descubrir deportistas» (FEED-011): sugeridos y búsqueda. Espera
/// [debounce] tras la última letra; una respuesta vieja nunca pisa a la
/// nueva. Al seguir a alguien la fila se queda, en «Siguiendo».
class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  DiscoverBloc({
    required this._find,
    required WatchSocial watchSocial,
    this.debounce = const Duration(milliseconds: 350),
  }) : super(const DiscoverState()) {
    on<DiscoverStarted>((e, emit) => _load(emit));
    on<DiscoverRetried>((e, emit) => _load(emit));
    on<DiscoverQueryChanged>(_onQuery);
    on<_DiscoverChanged>((e, emit) {
      switch (e.change) {
        case AthleteChanged(:final athlete):
          emit(
            state.copyWith(
              athletes: [
                for (final a in state.athletes)
                  a.id == athlete.id ? athlete : a,
              ],
            ),
          );
        case AthleteBlocked(:final athleteId):
          emit(
            state.copyWith(
              athletes: [...state.athletes.where((a) => a.id != athleteId)],
            ),
          );
        default:
          break;
      }
    });
    _changes = watchSocial().listen((c) => add(_DiscoverChanged(c)));
  }

  final FindAthletes _find;
  final Duration debounce;
  late final StreamSubscription<SocialChange> _changes;
  int _request = 0;

  Future<void> _onQuery(
    DiscoverQueryChanged e,
    Emitter<DiscoverState> emit,
  ) async {
    if (e.query.trim() == state.query.trim()) return;
    emit(state.copyWith(query: e.query));
    final request = ++_request;
    await Future<void>.delayed(debounce);
    if (request == _request && !isClosed) await _load(emit);
  }

  Future<void> _load(Emitter<DiscoverState> emit) async {
    final request = ++_request;
    emit(state.copyWith(status: DiscoverStatus.loading));
    final r = await _find(state.query);
    if (request != _request) return;
    emit(switch (r) {
      Ok(:final value) => state.copyWith(
        status: DiscoverStatus.ready,
        athletes: value,
      ),
      Err() => state.copyWith(status: DiscoverStatus.failure),
    });
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
