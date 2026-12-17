import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/club_elsa.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../club_status.dart';

part 'race_bonus_event.dart';
part 'race_bonus_state.dart';

/// Bono de carrera (CLB-018): elegir carrera, confirmar y ver el código.
/// El canje no se repite con dos toques (lo cuida `IssueRaceBonus`).
class RaceBonusBloc extends Bloc<RaceBonusEvent, RaceBonusState> {
  RaceBonusBloc({required this._get, required this._issue})
    : super(const RaceBonusState()) {
    on<RaceBonusStarted>(_onStarted);
    on<RaceBonusRaceSelected>(
      (e, emit) => emit(state.copyWith(selected: () => e.raceId)),
    );
    on<RaceBonusIssueRequested>(_onIssue);
  }

  final GetRaceBonus _get;
  final IssueRaceBonus _issue;

  Future<void> _onStarted(
    RaceBonusStarted e,
    Emitter<RaceBonusState> emit,
  ) async {
    emit(state.copyWith(status: ClubStatus.loading));
    final r = await _get(const NoParams());
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: ClubStatus.ready,
            offer: () => value,
            code: () => value.lastIssued,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: ClubStatus.failure,
            failure: () => failureTypeOf(failure),
          ),
        );
    }
  }

  Future<void> _onIssue(
    RaceBonusIssueRequested e,
    Emitter<RaceBonusState> emit,
  ) async {
    final offer = state.offer;
    final race = state.selected;
    if (offer == null || race == null || state.issuing) return;
    emit(state.copyWith(issuing: true));
    final r = await _issue((offer, race));
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            issuing: false,
            code: () => value,
            issuedId: state.issuedId + 1,
          ),
        );
      case Err(:final failure):
        if (failureTypeOf(failure) == ClubElsaFailureType.busy) return;
        emit(
          state.copyWith(
            issuing: false,
            notice: () => failureTypeOf(failure),
            noticeId: state.noticeId + 1,
          ),
        );
    }
  }
}
