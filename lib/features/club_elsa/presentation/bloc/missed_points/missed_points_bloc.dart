import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../billing/domain/usecases/billing_usecases.dart';
import '../../../domain/entities/club_elsa.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../club_status.dart';

part 'missed_points_event.dart';
part 'missed_points_state.dart';

/// Puntos que dejaste de ganar (CLB-014): el cálculo de un mes cerrado.
/// Parte del mes actual; si aún no está listo, ofrece el anterior.
class MissedPointsBloc extends Bloc<MissedPointsEvent, MissedPointsState> {
  MissedPointsBloc({required this._getMissed, Clock? now})
    : _now = now ?? DateTime.now,
      super(const MissedPointsState()) {
    on<MissedPointsStarted>(
      (e, emit) => _load(emit, DateTime(_now().year, _now().month)),
    );
    on<MissedPointsMonthChanged>((e, emit) => _load(emit, e.month));
  }

  final GetMissedPoints _getMissed;
  final Clock _now;

  Future<void> _load(Emitter<MissedPointsState> emit, DateTime month) async {
    emit(state.copyWith(status: ClubStatus.loading, month: () => month));
    final r = await _getMissed(month);
    switch (r) {
      case Ok(:final value):
        emit(state.copyWith(status: ClubStatus.ready, data: () => value));
      case Err(:final failure):
        emit(
          state.copyWith(
            status: ClubStatus.failure,
            failure: () => failureTypeOf(failure),
          ),
        );
    }
  }
}
