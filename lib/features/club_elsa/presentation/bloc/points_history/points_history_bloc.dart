import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/club_elsa.dart';
import '../../../domain/entities/club_elsa_failure.dart';
import '../../../domain/usecases/club_elsa_usecases.dart';
import '../club_status.dart';

part 'points_history_event.dart';
part 'points_history_state.dart';

/// Historial de puntos (CLB-012): movimientos de 10 en 10 con filtro y los
/// lotes por vencer, que salen del saldo.
class PointsHistoryBloc extends Bloc<PointsHistoryEvent, PointsHistoryState> {
  PointsHistoryBloc({required this._getMovements, required this._getBalance})
    : super(const PointsHistoryState()) {
    on<PointsHistoryStarted>(_onStarted);
    on<PointsHistoryFilterChanged>(_onFilter);
    on<PointsHistoryMoreRequested>(_onMore);
  }

  final GetPointMovements _getMovements;
  final GetClubBalance _getBalance;

  Future<void> _onStarted(
    PointsHistoryStarted e,
    Emitter<PointsHistoryState> emit,
  ) async {
    emit(state.copyWith(status: ClubStatus.loading));
    final balance = await _getBalance(const NoParams());
    if (balance case Ok(:final value)) {
      emit(state.copyWith(balance: () => value));
    }
    await _load(emit);
  }

  Future<void> _onFilter(
    PointsHistoryFilterChanged e,
    Emitter<PointsHistoryState> emit,
  ) async {
    if (e.filter == state.filter && state.status == ClubStatus.ready) return;
    emit(
      state.copyWith(
        filter: e.filter,
        status: ClubStatus.loading,
        items: const [],
        nextCursor: () => null,
      ),
    );
    await _load(emit);
  }

  Future<void> _load(Emitter<PointsHistoryState> emit) async {
    final filter = state.filter;
    final r = await _getMovements(MovementsParams(filter));
    if (filter != state.filter) return;
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: ClubStatus.ready,
            items: value.items,
            nextCursor: () => value.nextCursor,
            failure: () => null,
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

  Future<void> _onMore(
    PointsHistoryMoreRequested e,
    Emitter<PointsHistoryState> emit,
  ) async {
    final cursor = state.nextCursor;
    if (cursor == null || state.loadingMore) return;
    emit(state.copyWith(loadingMore: true, moreFailed: false));
    final filter = state.filter;
    final r = await _getMovements(MovementsParams(filter, cursor: cursor));
    if (filter != state.filter) return;
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(
            loadingMore: false,
            items: [...state.items, ...value.items],
            nextCursor: () => value.nextCursor,
          ),
        );
      case Err():
        emit(state.copyWith(loadingMore: false, moreFailed: true));
    }
  }
}
