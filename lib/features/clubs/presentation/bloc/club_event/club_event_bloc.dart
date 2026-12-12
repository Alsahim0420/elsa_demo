import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/club.dart';
import '../../../domain/entities/club_change.dart';
import '../../../domain/entities/club_content.dart';
import '../../../domain/entities/club_failure.dart';
import '../../../domain/usecases/get_club.dart';
import '../../../domain/usecases/get_club_event.dart';
import '../../../domain/usecases/watch_clubs.dart';

part 'club_event_event.dart';
part 'club_event_state.dart';

/// Detalle de un evento del club (CLUB-024).
class ClubEventDetailBloc
    extends Bloc<ClubEventDetailPageEvent, ClubEventDetailState> {
  ClubEventDetailBloc({
    required this._getEvent,
    required this._getClub,
    required WatchClubs watchClubs,
  }) : super(const ClubEventDetailState()) {
    on<ClubEventDetailStarted>(_onStarted);
    on<_ClubEventDetailChangedElsewhere>((e, emit) {
      switch (e.change) {
        case ClubEventChanged(:final event) when event.id == state.event?.id:
          emit(state.copyWith(event: event));
        case ClubUpdated(:final club) when club.id == state.club?.id:
          emit(state.copyWith(club: club));
        default:
          break;
      }
    });
    _changes = watchClubs().listen(
      (c) => add(_ClubEventDetailChangedElsewhere(c)),
    );
  }

  final GetClubEvent _getEvent;
  final GetClub _getClub;
  late final StreamSubscription<ClubChange> _changes;

  Future<void> _onStarted(
    ClubEventDetailStarted e,
    Emitter<ClubEventDetailState> emit,
  ) async {
    emit(const ClubEventDetailState());
    switch (await _getEvent(e.eventId)) {
      case Ok(:final value):
        // El club da los permisos; sin él no se sabe qué mostrar.
        emit(switch (await _getClub(value.clubId)) {
          Ok(value: final club) => state.copyWith(
            status: ClubItemStatus.ready,
            event: value,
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
