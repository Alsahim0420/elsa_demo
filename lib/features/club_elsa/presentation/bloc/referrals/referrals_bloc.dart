import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/club_elsa.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../club_status.dart';

part 'referrals_event.dart';
part 'referrals_state.dart';

/// Referidos (CLB-022) con mi código de auth. Si no se puede compartir
/// fuera de la app, la pantalla copia el enlace.
class ReferralsBloc extends Bloc<ReferralsEvent, ReferralsState> {
  ReferralsBloc({required this._get, required this._share})
    : super(const ReferralsState()) {
    on<ReferralsStarted>(_onStarted);
    on<ReferralShareRequested>(_onShare);
  }

  final GetReferrals _get;
  final ShareReferral _share;

  Future<void> _onStarted(
    ReferralsStarted e,
    Emitter<ReferralsState> emit,
  ) async {
    emit(state.copyWith(status: ClubStatus.loading));
    final r = await _get(const NoParams());
    switch (r) {
      case Ok(:final value):
        emit(state.copyWith(status: ClubStatus.ready, info: () => value));
      case Err(:final failure):
        emit(
          state.copyWith(
            status: ClubStatus.failure,
            failure: () => failureTypeOf(failure),
          ),
        );
    }
  }

  Future<void> _onShare(
    ReferralShareRequested e,
    Emitter<ReferralsState> emit,
  ) async {
    final r = await _share(e.text);
    emit(
      r is Ok
          ? state.copyWith(sharedId: state.sharedId + 1)
          : state.copyWith(copyId: state.copyId + 1),
    );
  }
}
