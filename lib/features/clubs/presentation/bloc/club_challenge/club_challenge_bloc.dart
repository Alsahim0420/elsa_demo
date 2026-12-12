import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/club.dart';
import '../../../domain/entities/club_change.dart';
import '../../../domain/entities/club_content.dart';
import '../../../domain/entities/club_failure.dart';
import '../../../domain/usecases/get_club.dart';
import '../../../domain/usecases/get_club_challenge.dart';
import '../../../domain/usecases/watch_clubs.dart';
import '../club_event/club_event_bloc.dart' show ClubItemStatus;

part 'club_challenge_event.dart';
part 'club_challenge_state.dart';

/// Detalle de un reto del club (RET-010 y 014).
class ClubChallengeDetailBloc
    extends Bloc<ClubChallengeDetailPageEvent, ClubChallengeDetailState> {
  ClubChallengeDetailBloc({
    required this._getChallenge,
    required this._getClub,
    required WatchClubs watchClubs,
  }) : super(const ClubChallengeDetailState()) {
    on<ClubChallengeDetailStarted>(_onStarted);
    on<_ClubChallengeDetailChangedElsewhere>((e, emit) {
      switch (e.change) {
        case ClubChallengeChanged(:final challenge)
            when challenge.id == state.challenge?.id:
          emit(state.copyWith(challenge: challenge));
        case ClubUpdated(:final club) when club.id == state.club?.id:
          emit(state.copyWith(club: club));
        default:
          break;
      }
    });
    _changes = watchClubs().listen(
      (c) => add(_ClubChallengeDetailChangedElsewhere(c)),
    );
  }

  final GetClubChallenge _getChallenge;
  final GetClub _getClub;
  late final StreamSubscription<ClubChange> _changes;

  Future<void> _onStarted(
    ClubChallengeDetailStarted e,
    Emitter<ClubChallengeDetailState> emit,
  ) async {
    emit(const ClubChallengeDetailState());
    switch (await _getChallenge(e.challengeId)) {
      case Ok(:final value):
        // El club da los permisos; sin él no se sabe qué mostrar.
        emit(switch (await _getClub(value.clubId)) {
          Ok(value: final club) => state.copyWith(
            status: ClubItemStatus.ready,
            challenge: value,
            club: club,
          ),
          Err() => state.copyWith(status: ClubItemStatus.failure),
        });
      case Err(:final failure):
        emit(
          state.copyWith(
            status: switch (failure) {
              ClubFailure(
                type: ClubFailureType.notFound || ClubFailureType.forbidden,
              ) =>
                ClubItemStatus.gone,
              _ => ClubItemStatus.failure,
            },
          ),
        );
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
