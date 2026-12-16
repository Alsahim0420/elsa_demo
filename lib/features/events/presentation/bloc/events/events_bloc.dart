import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../clubs/presentation/bloc/club_search/club_search_bloc.dart'
    show ClubMore;
import '../../../domain/entities/event.dart';
import '../../../domain/entities/event_change.dart';
import '../../../domain/entities/event_query.dart';
import '../../../domain/services/event_rules.dart';
import '../../../domain/usecases/get_events.dart';
import '../../../domain/usecases/watch_events.dart';

part 'events_event.dart';
part 'events_state.dart';

/// Lista de eventos (EVT-002 y 003): «Mis eventos», «Descubrir» o
/// «Eventos pasados», con búsqueda, filtros, orden y páginas.
class EventsBloc extends Bloc<EventsEvent, EventsState> {
  EventsBloc({
    required this._getEvents,
    required WatchEvents watchEvents,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const EventsState()) {
    on<EventsStarted>((e, emit) => _load(emit, e.filter ?? state.filter));
    on<EventsRefreshed>((e, emit) => _load(emit, state.filter, keep: true));
    on<EventsFilterChanged>((e, emit) => _load(emit, e.filter));
    on<EventsMoreRequested>(_onMore);
    on<_EventsChanged>(_onChanged);
    _changes = watchEvents().listen((c) {
      if (c is EventUpdated) add(_EventsChanged(c.event));
    });
  }

  final GetEvents _getEvents;
  final DateTime Function() _now;
  late final StreamSubscription<EventChange> _changes;

  /// Sube con cada carga: lo que llegue de una anterior se descarta.
  int _request = 0;

  Future<void> _load(
    Emitter<EventsState> emit,
    EventFilter filter, {
    bool keep = false,
  }) async {
    final request = ++_request;
    final quiet = keep && state.status == EventsStatus.ready;
    emit(
      quiet
          ? state.copyWith(refreshing: true)
          : state.copyWith(
              status: EventsStatus.loading,
              filter: filter,
              all: const [],
              cursor: () => null,
              more: ClubMore.idle,
              refreshing: true,
            ),
    );
    final r = await _getEvents(EventsQuery(filter));
    if (request != _request) return;
    emit(switch (r) {
      Ok(:final value) => state.copyWith(
        status: EventsStatus.ready,
        all: value.items,
        cursor: () => value.nextCursor,
        total: value.total,
        sportCounts: value.sportCounts,
        cities: value.cities,
        more: ClubMore.idle,
        refreshing: false,
      ),
      Err() => state.copyWith(
        status: quiet ? EventsStatus.ready : EventsStatus.failure,
        refreshing: false,
        refreshFailedId: state.refreshFailedId + (quiet ? 1 : 0),
      ),
    });
  }

  Future<void> _onMore(EventsMoreRequested e, Emitter<EventsState> emit) async {
    if (state.cursor == null ||
        state.more == ClubMore.loading ||
        state.refreshing) {
      return;
    }
    final request = _request;
    emit(state.copyWith(more: ClubMore.loading));
    final r = await _getEvents(EventsQuery(state.filter, cursor: state.cursor));
    if (request != _request) return;
    switch (r) {
      case Ok(:final value):
        final known = {for (final x in state.all) x.id};
        emit(
          state.copyWith(
            all: [
              ...state.all,
              for (final x in value.items)
                if (!known.contains(x.id)) x,
            ],
            cursor: () => value.nextCursor,
            more: ClubMore.idle,
          ),
        );
      case Err():
        emit(state.copyWith(more: ClubMore.failure));
    }
  }

  /// Lo que deja de cumplir la lista se queda sin verse: si el cambio falla,
  /// vuelve a su sitio. Lo nuevo que la cumple entra en su orden.
  void _onChanged(_EventsChanged e, Emitter<EventsState> emit) {
    if (state.status != EventsStatus.ready) return;
    final x = e.event;
    final known = state.all.any((y) => y.id == x.id);
    // Sin todo cargado, uno que no está puede venir en otra página.
    final fits =
        (state.filter.scope == EventScope.mine || state.cursor == null) &&
        state.fits(x, _now());
    if (!known && !fits) return;
    final all = [for (final y in state.all) y.id == x.id ? x : y];
    if (!known) {
      all
        ..add(x)
        ..sort(
          (a, b) => state.filter.scope == EventScope.past
              ? b.startsAt.compareTo(a.startsAt)
              : a.startsAt.compareTo(b.startsAt),
        );
    }
    emit(state.copyWith(all: all));
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
