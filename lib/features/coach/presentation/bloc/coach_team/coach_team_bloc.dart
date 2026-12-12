import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/coach_agent.dart';
import '../../../domain/usecases/get_coach_team.dart';

part 'coach_team_event.dart';
part 'coach_team_state.dart';

/// «Tu equipo» (COA-003): los agentes del equipo IA.
class CoachTeamBloc extends Bloc<CoachTeamEvent, CoachTeamState> {
  CoachTeamBloc({required this._getTeam}) : super(const CoachTeamState()) {
    on<CoachTeamStarted>(_onStarted);
    on<CoachTeamRetried>(_onStarted);
  }

  final GetCoachTeam _getTeam;

  Future<void> _onStarted(
    CoachTeamEvent e,
    Emitter<CoachTeamState> emit,
  ) async {
    emit(state.copyWith(status: CoachTeamStatus.loading));
    switch (await _getTeam(const NoParams())) {
      case Ok(:final value):
        emit(state.copyWith(status: CoachTeamStatus.ready, agents: value));
      case Err():
        emit(state.copyWith(status: CoachTeamStatus.failure));
    }
  }
}
