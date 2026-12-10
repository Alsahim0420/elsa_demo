import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/goal.dart';
import '../../../domain/entities/ranking.dart';
import '../../../domain/usecases/get_current_plan.dart';
import '../../../domain/usecases/get_goal.dart';
import '../../../domain/usecases/get_goal_ranking.dart';
import '../../../domain/usecases/join_goal.dart';

part 'goal_detail_event.dart';
part 'goal_detail_state.dart';

/// `OBJ-005/001 · Detalle del objetivo` con la pestaña `OBJ-008 · Ranking`
/// y el `OBJ-007 · Aviso de reemplazo` al unirse.
class GoalDetailBloc extends Bloc<GoalDetailEvent, GoalDetailState> {
  GoalDetailBloc({
    required this._getGoal,
    required this._getGoalRanking,
    required this._getCurrentPlan,
    required this._joinGoal,
    DateTime Function() now = DateTime.now,
  }) : super(GoalDetailState(today: now())) {
    on<GoalDetailStarted>(_onStarted);
    on<GoalDetailTabChanged>(_onTab);
    on<GoalDetailMetricChanged>(_onMetric);
    on<GoalDetailJoinPressed>(_onJoinPressed);
    on<GoalDetailJoinConfirmed>((e, emit) => _join(emit));
    on<GoalDetailJoinCancelled>(
      (e, emit) => emit(state.copyWith(join: GoalJoinStatus.idle)),
    );
  }

  final GetGoal _getGoal;
  final GetGoalRanking _getGoalRanking;
  final GetCurrentPlan _getCurrentPlan;
  final JoinGoal _joinGoal;

  Future<void> _onStarted(
    GoalDetailStarted e,
    Emitter<GoalDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        goalId: e.goalId,
        status: GoalDetailStatus.loading,
        failure: () => null,
      ),
    );
    final goal = await _getGoal(e.goalId);
    final plan = await _getCurrentPlan(const NoParams());
    emit(switch (goal) {
      Ok(:final value) => state.copyWith(
        status: GoalDetailStatus.ready,
        goal: () => value,
        currentPlan: () => plan.fold((p) => p, (_) => null),
      ),
      Err(:final failure) => state.copyWith(
        status: GoalDetailStatus.failure,
        failure: () => failure,
      ),
    });
  }

  Future<void> _onTab(
    GoalDetailTabChanged e,
    Emitter<GoalDetailState> emit,
  ) async {
    emit(state.copyWith(tab: e.tab));
    if (e.tab == GoalDetailTab.ranking && state.ranking == null) {
      await _loadRanking(emit);
    }
  }

  Future<void> _onMetric(
    GoalDetailMetricChanged e,
    Emitter<GoalDetailState> emit,
  ) async {
    // La métrica y «cargando» van juntas: nunca se ve el ranking de la otra.
    emit(
      state.copyWith(metric: e.metric, rankingStatus: RankingStatus.loading),
    );
    await _loadRanking(emit);
  }

  Future<void> _loadRanking(Emitter<GoalDetailState> emit) async {
    final metric = state.metric;
    emit(state.copyWith(rankingStatus: RankingStatus.loading));
    final result = await _getGoalRanking(
      GetGoalRankingParams(state.goalId, metric),
    );
    if (metric != state.metric) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        rankingStatus: RankingStatus.ready,
        ranking: () => value,
      ),
      Err() => state.copyWith(rankingStatus: RankingStatus.failure),
    });
  }

  Future<void> _onJoinPressed(
    GoalDetailJoinPressed e,
    Emitter<GoalDetailState> emit,
  ) async {
    if (state.needsReplaceConfirmation) {
      emit(state.copyWith(join: GoalJoinStatus.confirming));
    } else {
      await _join(emit);
    }
  }

  Future<void> _join(Emitter<GoalDetailState> emit) async {
    emit(state.copyWith(join: GoalJoinStatus.joining, failure: () => null));
    final result = await _joinGoal(state.goalId);
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        join: GoalJoinStatus.joined,
        goal: () => value,
        currentPlan: () => CurrentPlan(value.name),
      ),
      Err(:final failure) => state.copyWith(
        join: GoalJoinStatus.idle,
        failure: () => failure,
      ),
    });
  }
}
