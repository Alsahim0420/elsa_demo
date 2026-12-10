import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/session.dart';
import '../../../domain/usecases/get_week_sessions.dart';

part 'week_sessions_event.dart';
part 'week_sessions_state.dart';

/// Sesiones de la semana en la tarjeta provisional de «Entreno» (Inicio).
class WeekSessionsBloc extends Bloc<WeekSessionsEvent, WeekSessionsState> {
  WeekSessionsBloc({required this._getWeekSessions})
    : super(const WeekSessionsState()) {
    on<WeekSessionsRequested>(_onRequested);
  }

  final GetWeekSessions _getWeekSessions;

  Future<void> _onRequested(
    WeekSessionsRequested e,
    Emitter<WeekSessionsState> emit,
  ) async {
    emit(state.copyWith(status: WeekSessionsStatus.loading));
    final result = await _getWeekSessions(const NoParams());
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        status: WeekSessionsStatus.ready,
        sessions: value,
      ),
      Err() => state.copyWith(status: WeekSessionsStatus.failure),
    });
  }
}
