import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/club_elsa.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../club_status.dart';

part 'level_benefits_event.dart';
part 'level_benefits_state.dart';

/// Beneficios de nivel (CLB-019): la salida gratis se reclama aquí y su
/// código sale en una hoja. El saldo y el plan vienen de `ClubBalanceBloc`.
class LevelBenefitsBloc extends Bloc<LevelBenefitsEvent, LevelBenefitsState> {
  LevelBenefitsBloc({required this._getRide, required this._claim})
    : super(const LevelBenefitsState()) {
    on<LevelBenefitsStarted>(_onStarted);
    on<FreeRideClaimRequested>(_onClaim);
  }

  final GetFreeRide _getRide;
  final ClaimFreeRide _claim;

  Future<void> _onStarted(
    LevelBenefitsStarted e,
    Emitter<LevelBenefitsState> emit,
  ) async {
    emit(state.copyWith(status: ClubStatus.loading));
    final r = await _getRide(const NoParams());
    switch (r) {
      case Ok(:final value):
        emit(state.copyWith(status: ClubStatus.ready, ride: () => value));
      case Err(:final failure):
        emit(
          state.copyWith(
            status: ClubStatus.failure,
            failure: () => failureTypeOf(failure),
          ),
        );
    }
  }

  Future<void> _onClaim(
    FreeRideClaimRequested e,
    Emitter<LevelBenefitsState> emit,
  ) async {
    final ride = state.ride;
    if (ride == null || state.claiming) return;
    if (ride.code != null) {
      // Ya la reclamé: se vuelve a mostrar el código.
      emit(state.copyWith(claimedId: state.claimedId + 1));
      return;
    }
    emit(state.copyWith(claiming: true));
    final r = await _claim(ride);
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            claiming: false,
            ride: () => value,
            claimedId: state.claimedId + 1,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            claiming: false,
            notice: () => failureTypeOf(failure),
            noticeId: state.noticeId + 1,
          ),
        );
    }
  }
}
