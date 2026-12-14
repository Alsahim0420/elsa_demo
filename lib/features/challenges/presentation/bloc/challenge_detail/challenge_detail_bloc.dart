import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../clubs/domain/entities/club.dart';
import '../../../../clubs/domain/entities/club_change.dart';
import '../../../../clubs/domain/usecases/watch_clubs.dart';
import '../../../../clubs/presentation/bloc/club_event/club_event_bloc.dart'
    show ClubItemStatus;
import '../../../../integrations/domain/usecases/get_connections.dart';
import '../../../../integrations/domain/usecases/sync_integration.dart';
import '../../../domain/entities/challenge.dart';
import '../../../domain/entities/challenge_change.dart';
import '../../../domain/entities/challenge_failure.dart';
import '../../../domain/usecases/get_challenge.dart';
import '../../../domain/usecases/get_challenge_clubs.dart';
import '../../../domain/usecases/watch_challenges.dart';

part 'challenge_detail_event.dart';
part 'challenge_detail_state.dart';

/// Detalle de un reto (RET-010 a 014): el reto, mi participación, los clubes
/// inscritos y «Sincronizar actividades». El ranking tiene su propio bloc.
class ChallengeDetailBloc
    extends Bloc<ChallengeDetailEvent, ChallengeDetailState> {
  ChallengeDetailBloc({
    required this._getChallenge,
    required this._getClubs,
    required this._getConnections,
    required this._sync,
    required WatchChallenges watchChallenges,
    required WatchClubs watchClubs,
  }) : super(const ChallengeDetailState()) {
    on<ChallengeDetailStarted>(_onStarted);
    on<ChallengeTabSelected>((e, emit) async {
      emit(state.copyWith(tab: e.tab));
      if (e.tab == ChallengeTab.clubs) await _loadClubs(emit);
    });
    on<ChallengeClubsRetried>((e, emit) => _loadClubs(emit));
    on<ChallengeSyncRequested>(_onSync);
    on<_ChallengeDetailChanged>((e, emit) async {
      switch (e.change) {
        case ChallengeUpdated(:final challenge)
            when challenge.id == state.challenge?.id:
          emit(state.copyWith(challenge: challenge));
        case ChallengeClubsChanged(:final challengeId)
            when challengeId == state.challenge?.id:
          await _loadClubs(emit, force: true);
        default:
          break;
      }
    });
    on<_ChallengeClubChanged>((e, emit) {
      if (e.club.id == state.club?.id) emit(state.copyWith(club: e.club));
    });
    _changes = watchChallenges().listen((c) => add(_ChallengeDetailChanged(c)));
    _clubChanges = watchClubs().listen((c) {
      if (c is ClubUpdated) add(_ChallengeClubChanged(c.club));
    });
  }

  final GetChallenge _getChallenge;
  final GetChallengeClubs _getClubs;
  final GetConnections _getConnections;
  final SyncIntegration _sync;
  late final StreamSubscription<ChallengeChange> _changes;
  late final StreamSubscription<ClubChange> _clubChanges;

  Future<void> _onStarted(
    ChallengeDetailStarted e,
    Emitter<ChallengeDetailState> emit,
  ) async {
    emit(ChallengeDetailState(tab: e.tab ?? state.tab));
    switch (await _getChallenge(e.challengeId)) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: ClubItemStatus.ready,
            challenge: value.challenge,
            club: value.club,
          ),
        );
        if (state.tab == ChallengeTab.clubs) await _loadClubs(emit);
      case Err(:final failure):
        emit(
          state.copyWith(
            status: switch (failure) {
              ChallengeFailure(
                type: ChallengeFailureType.notFound ||
                    ChallengeFailureType.forbidden,
              ) =>
                ClubItemStatus.gone,
              _ => ClubItemStatus.failure,
            },
          ),
        );
    }
  }

  Future<void> _loadClubs(
    Emitter<ChallengeDetailState> emit, {
    bool force = false,
  }) async {
    final c = state.challenge;
    if (c == null ||
        state.clubsStatus == ChallengeClubsStatus.loading ||
        (state.clubsStatus == ChallengeClubsStatus.ready && !force)) {
      return;
    }
    // Al volver a cargar se queda a la vista lo que había.
    if (state.clubsStatus != ChallengeClubsStatus.ready) {
      emit(state.copyWith(clubsStatus: ChallengeClubsStatus.loading));
    }
    emit(switch (await _getClubs(c)) {
      Ok(:final value) => state.copyWith(
        clubs: value,
        clubsStatus: ChallengeClubsStatus.ready,
      ),
      Err() => state.copyWith(clubsStatus: ChallengeClubsStatus.failure),
    });
  }

  /// Sincroniza lo que esté conectado. Lo nuevo suma solo: llega por el
  /// flujo de actividades.
  Future<void> _onSync(
    ChallengeSyncRequested e,
    Emitter<ChallengeDetailState> emit,
  ) async {
    if (state.syncing) return;
    emit(state.copyWith(syncing: true));
    var added = 0;
    var synced = 0;
    ChallengeSyncResult result;
    switch (await _getConnections(const NoParams())) {
      case Err():
        result = ChallengeSyncResult.failed;
      case Ok(value: final all):
        final linked = [...all.where((c) => c.status.isLinked)];
        for (final c in linked) {
          if (await _sync(c.provider) case Ok(:final value)) {
            synced++;
            added += value.activities.length;
          }
        }
        result = linked.isEmpty
            ? ChallengeSyncResult.notConnected
            : synced == 0
            ? ChallengeSyncResult.failed
            : ChallengeSyncResult.done;
    }
    emit(
      state.copyWith(
        syncing: false,
        syncResult: result,
        syncAdded: added,
        syncId: state.syncId + 1,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    await _clubChanges.cancel();
    return super.close();
  }
}
