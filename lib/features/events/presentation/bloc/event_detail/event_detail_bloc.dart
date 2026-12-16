import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/domain/person_ref.dart';
import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../clubs/presentation/bloc/club_search/club_search_bloc.dart'
    show ClubMore;
import '../../../domain/entities/event.dart';
import '../../../domain/entities/event_change.dart';
import '../../../domain/entities/event_failure.dart';
import '../../../domain/entities/event_viewer.dart';
import '../../../domain/usecases/get_event.dart';
import '../../../domain/usecases/get_event_viewer.dart';
import '../../../domain/usecases/get_participants.dart';
import '../../../domain/usecases/watch_events.dart';

part 'event_detail_event.dart';
part 'event_detail_state.dart';

/// Detalle del evento (EVT-010): Info y Participantes. Los cambios de
/// cualquier pantalla (inscribirse, cancelar…) llegan por el repositorio.
class EventDetailBloc extends Bloc<EventDetailEvent, EventDetailState> {
  EventDetailBloc({
    required this._getEvent,
    required this._getViewer,
    required this._getParticipants,
    required WatchEvents watchEvents,
  }) : super(const EventDetailState()) {
    on<EventDetailStarted>(_onStarted);
    on<EventDetailTabSelected>((e, emit) async {
      emit(state.copyWith(tab: e.tab));
      if (e.tab == EventTab.participants) await _loadParticipants(emit);
    });
    on<EventParticipantsRetried>(
      (e, emit) => _loadParticipants(emit, force: true),
    );
    on<EventParticipantsMoreRequested>(_onMore);
    on<_EventDetailChanged>((e, emit) {
      if (e.event.id == state.eventId) {
        emit(state.copyWith(status: EventDetailStatus.ready, event: e.event));
      }
    });
    on<_EventParticipantsChanged>((e, emit) async {
      if (e.eventId != state.eventId ||
          state.participantsStatus == EventSectionStatus.idle) {
        return;
      }
      await _loadParticipants(emit, force: true);
    });
    _changes = watchEvents().listen((c) {
      switch (c) {
        case EventUpdated(:final event):
          add(_EventDetailChanged(event));
        case EventParticipantsChanged(:final eventId):
          add(_EventParticipantsChanged(eventId));
        case EventTicketsChanged():
          break;
      }
    });
  }

  final GetEvent _getEvent;
  final GetEventViewer _getViewer;
  final GetParticipants _getParticipants;
  late final StreamSubscription<EventChange> _changes;

  Future<void> _onStarted(
    EventDetailStarted e,
    Emitter<EventDetailState> emit,
  ) async {
    emit(EventDetailState(eventId: e.eventId, tab: state.tab));
    final (r, viewer) = await (
      _getEvent(e.eventId),
      _getViewer(const NoParams()),
    ).wait;
    emit(
      state.copyWith(
        viewer: switch (viewer) {
          Ok(:final value) => value,
          Err() => null,
        },
      ),
    );
    switch (r) {
      case Ok(:final value):
        emit(state.copyWith(status: EventDetailStatus.ready, event: value));
        if (state.tab == EventTab.participants) await _loadParticipants(emit);
      case Err(:final failure):
        emit(
          state.copyWith(
            status: failure == const EventFailure(EventFailureType.notFound)
                ? EventDetailStatus.gone
                : EventDetailStatus.failure,
          ),
        );
    }
  }

  Future<void> _loadParticipants(
    Emitter<EventDetailState> emit, {
    bool force = false,
  }) async {
    final now = state.participantsStatus;
    if (state.event == null ||
        now == EventSectionStatus.loading ||
        (now == EventSectionStatus.ready && !force)) {
      return;
    }
    if (now != EventSectionStatus.ready) {
      emit(state.copyWith(participantsStatus: EventSectionStatus.loading));
    }
    final r = await _getParticipants(ParticipantsQuery(state.eventId));
    emit(switch (r) {
      Ok(:final value) => state.copyWith(
        participants: value.items,
        cursor: () => value.nextCursor,
        more: ClubMore.idle,
        participantsStatus: EventSectionStatus.ready,
      ),
      Err() => state.copyWith(
        participantsStatus: now == EventSectionStatus.ready
            ? EventSectionStatus.ready
            : EventSectionStatus.failure,
      ),
    });
  }

  Future<void> _onMore(
    EventParticipantsMoreRequested e,
    Emitter<EventDetailState> emit,
  ) async {
    if (state.cursor == null || state.more == ClubMore.loading) return;
    emit(state.copyWith(more: ClubMore.loading));
    final r = await _getParticipants(
      ParticipantsQuery(state.eventId, cursor: state.cursor),
    );
    switch (r) {
      case Ok(:final value):
        final known = {for (final p in state.participants) p.id};
        emit(
          state.copyWith(
            participants: [
              ...state.participants,
              for (final p in value.items)
                if (!known.contains(p.id)) p,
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
