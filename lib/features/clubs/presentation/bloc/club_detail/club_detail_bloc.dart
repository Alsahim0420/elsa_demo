import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../challenges/domain/entities/challenge.dart';
import '../../../../challenges/domain/entities/challenge_change.dart';
import '../../../../challenges/domain/usecases/get_club_challenges.dart';
import '../../../../challenges/domain/usecases/watch_challenges.dart';
import '../../../../events/domain/entities/event.dart';
import '../../../../events/domain/entities/event_change.dart';
import '../../../../events/domain/usecases/get_club_events.dart';
import '../../../../events/domain/usecases/watch_events.dart';
import '../../../domain/entities/club.dart';
import '../../../domain/entities/club_change.dart';
import '../../../domain/entities/club_content.dart';
import '../../../domain/entities/club_failure.dart';
import '../../../domain/entities/club_member.dart';
import '../../../domain/services/club_permissions.dart';
import '../../../domain/usecases/get_club.dart';
import '../../../domain/usecases/get_club_highlights.dart';
import '../../../domain/usecases/get_join_requests.dart';
import '../../../domain/usecases/watch_clubs.dart';
import '../club_search/club_search_bloc.dart';

part 'club_detail_event.dart';
part 'club_detail_state.dart';

/// El club por dentro (CLUB-023): cabecera, solicitudes y las secciones, que
/// se cargan la primera vez que se abren. Si mi permiso cambia (entro, me
/// hacen administradora), carga lo que ahora sí puedo ver.
class ClubDetailBloc extends Bloc<ClubDetailEvent, ClubDetailState> {
  ClubDetailBloc({
    required this._getClub,
    required this._getEvents,
    required this._getChallenges,
    required this._getHighlights,
    required this._getRequests,
    required WatchClubs watchClubs,
    required WatchChallenges watchChallenges,
    required WatchEvents watchEvents,
  }) : super(const ClubDetailState()) {
    on<ClubDetailStarted>(_onStarted);
    on<ClubSectionSelected>((e, emit) async {
      emit(state.copyWith(section: e.section));
      await _loadSection(emit, e.section);
    });
    on<ClubSectionRetried>(
      (e, emit) => _loadSection(emit, state.section, force: true),
    );
    on<ClubHighlightsMoreRequested>(_onMore);
    on<_ClubDetailChanged>(_onChanged);
    on<_ClubDetailUnlocked>((e, emit) => _loadVisible(emit));
    on<_ClubChallengeChanged>(_onChallenge);
    on<_ClubEventChanged>(_onEvent);
    _changes = watchClubs().listen((c) => add(_ClubDetailChanged(c)));
    _challengeChanges = watchChallenges().listen((c) {
      if (c is ChallengeUpdated) add(_ClubChallengeChanged(c.challenge));
    });
    _eventChanges = watchEvents().listen((c) {
      if (c is EventUpdated) add(_ClubEventChanged(c.event));
    });
  }

  final GetClub _getClub;
  final GetClubEvents _getEvents;
  final GetClubChallenges _getChallenges;
  final GetClubHighlights _getHighlights;
  final GetJoinRequests _getRequests;
  late final StreamSubscription<ClubChange> _changes;
  late final StreamSubscription<ChallengeChange> _challengeChanges;
  late final StreamSubscription<EventChange> _eventChanges;

  Future<void> _onStarted(
    ClubDetailStarted e,
    Emitter<ClubDetailState> emit,
  ) async {
    emit(
      ClubDetailState(clubId: e.clubId, section: e.section ?? state.section),
    );
    switch (await _getClub(e.clubId)) {
      case Ok(:final value):
        emit(state.copyWith(status: ClubDetailStatus.ready, club: () => value));
        await _loadVisible(emit);
      case Err(:final failure):
        emit(
          state.copyWith(
            status: failure == const ClubFailure(ClubFailureType.notFound)
                ? ClubDetailStatus.gone
                : ClubDetailStatus.failure,
          ),
        );
    }
  }

  Future<void> _loadVisible(Emitter<ClubDetailState> emit) async {
    await [_loadSection(emit, state.section), _loadRequests(emit)].wait;
  }

  Future<void> _loadRequests(Emitter<ClubDetailState> emit) async {
    final club = state.club;
    if (club == null || !ClubPermissions.can(club, ClubAction.reviewRequests)) {
      return;
    }
    // Si falla no se ve la tarjeta: lo demás del club sí sirve.
    if (await _getRequests(club) case Ok(:final value)) {
      emit(state.copyWith(requests: value));
    }
  }

  Future<void> _loadSection(
    Emitter<ClubDetailState> emit,
    ClubSection section, {
    bool force = false,
  }) async {
    final club = state.club;
    if (club == null || !ClubPermissions.can(club, ClubAction.viewContent)) {
      return;
    }
    final now = state.statusOf(section);
    if (now == ClubSectionStatus.loading ||
        (now == ClubSectionStatus.ready && !force)) {
      return;
    }
    emit(state.withStatus(section, ClubSectionStatus.loading));
    final id = club.id;
    final next = switch (section) {
      ClubSection.events => switch (await _getEvents(ClubEventsQuery(id))) {
        Ok(:final value) => state.copyWith(events: value),
        Err() => null,
      },
      ClubSection.challenges => switch (await _getChallenges(id)) {
        Ok(:final value) => state.copyWith(challenges: value),
        Err() => null,
      },
      ClubSection.highlights => switch (await _getHighlights(
        HighlightsQuery(id),
      )) {
        Ok(:final value) => state.copyWith(
          highlights: value.items,
          cursor: () => value.nextCursor,
          more: ClubMore.idle,
        ),
        Err() => null,
      },
    };
    emit(
      (next ?? state).withStatus(
        section,
        next == null ? ClubSectionStatus.failure : ClubSectionStatus.ready,
      ),
    );
  }

  Future<void> _onMore(
    ClubHighlightsMoreRequested e,
    Emitter<ClubDetailState> emit,
  ) async {
    if (state.cursor == null || state.more == ClubMore.loading) return;
    emit(state.copyWith(more: ClubMore.loading));
    final r = await _getHighlights(
      HighlightsQuery(state.clubId, cursor: state.cursor),
    );
    switch (r) {
      case Ok(:final value):
        final known = {for (final h in state.highlights) h.id};
        emit(
          state.copyWith(
            highlights: [
              ...state.highlights,
              for (final h in value.items)
                if (!known.contains(h.id)) h,
            ],
            cursor: () => value.nextCursor,
            more: ClubMore.idle,
          ),
        );
      case Err():
        emit(state.copyWith(more: ClubMore.failure));
    }
  }

  static List<T> _put<T>(List<T> all, T item, String Function(T) id) {
    final i = all.indexWhere((x) => id(x) == id(item));
    return i < 0 ? [...all, item] : ([...all]..[i] = item);
  }

  void _onChanged(_ClubDetailChanged e, Emitter<ClubDetailState> emit) {
    if (state.club == null) return;
    final id = state.clubId;
    switch (e.change) {
      case ClubUpdated(:final club) when club.id == id:
        final before = state.club!;
        emit(state.copyWith(status: ClubDetailStatus.ready, club: () => club));
        if ((club.isMember && !before.isMember) ||
            (club.isAdmin && !before.isAdmin)) {
          add(const _ClubDetailUnlocked());
        }
      case ClubRemoved(:final clubId) when clubId == id:
        emit(state.copyWith(status: ClubDetailStatus.deleted));
      case RequestRemoved(:final clubId, :final requestId) when clubId == id:
        emit(
          state.copyWith(
            requests: [...state.requests.where((r) => r.id != requestId)],
          ),
        );
      case RequestRestored(:final clubId, :final request) when clubId == id:
        emit(
          state.copyWith(requests: _put(state.requests, request, (r) => r.id)),
        );
      case ClubHighlightAdded(:final highlight) when highlight.clubId == id:
        final highlights = _put(state.highlights, highlight, (x) => x.id)
          ..sort(ClubHighlight.compare);
        emit(state.copyWith(highlights: highlights));
      default:
        break;
    }
  }

  /// Nuevo, editado, cerrado, o cambió mi participación.
  void _onChallenge(_ClubChallengeChanged e, Emitter<ClubDetailState> emit) {
    if (state.club == null || e.challenge.club?.id != state.clubId) return;
    emit(
      state.copyWith(
        challenges: _put(state.challenges, e.challenge, (x) => x.id),
      ),
    );
  }

  /// Nuevo, editado, cancelado, o cambió mi inscripción (mismo evento que
  /// en «12 · Eventos»).
  void _onEvent(_ClubEventChanged e, Emitter<ClubDetailState> emit) {
    final id = state.clubId;
    final event = e.event;
    final mine =
        event.club?.id == id || event.alliedClubs.any((c) => c.id == id);
    if (state.club == null || !mine) return;
    final events = _put(state.events, event, (x) => x.id)
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    emit(state.copyWith(events: events));
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    await _challengeChanges.cancel();
    await _eventChanges.cancel();
    return super.close();
  }
}
