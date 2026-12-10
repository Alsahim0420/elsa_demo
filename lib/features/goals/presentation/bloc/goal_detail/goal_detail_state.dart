part of 'goal_detail_bloc.dart';

enum GoalDetailStatus { loading, ready, failure }

enum GoalDetailTab { info, ranking }

enum RankingStatus { idle, loading, ready, failure }

/// Unirse: [confirming] muestra el aviso de reemplazo; [joined] lleva a los
/// datos del plan de carrera.
enum GoalJoinStatus { idle, confirming, joining, joined }

final class GoalDetailState {
  const GoalDetailState({
    required this.today,
    this.goalId = '',
    this.status = GoalDetailStatus.loading,
    this.goal,
    this.currentPlan,
    this.tab = GoalDetailTab.info,
    this.metric = RankingMetric.distance,
    this.rankingStatus = RankingStatus.idle,
    this.ranking,
    this.join = GoalJoinStatus.idle,
    this.failure,
  });

  final DateTime today;
  final String goalId;
  final GoalDetailStatus status;
  final Goal? goal;

  /// Plan con que entrena hoy la persona (el que se reemplaza).
  final CurrentPlan? currentPlan;
  final GoalDetailTab tab;
  final RankingMetric metric;
  final RankingStatus rankingStatus;
  final GoalRanking? ranking;
  final GoalJoinStatus join;
  final Failure? failure;

  bool get isJoining => join == GoalJoinStatus.joining;

  /// Hay otro plan en curso: unirse lo reemplaza y se avisa antes.
  bool get needsReplaceConfirmation {
    final plan = currentPlan;
    return plan != null && !(goal?.joined ?? false) && plan.name != goal?.name;
  }

  int? get daysLeft => goal?.daysUntil(today);

  GoalDetailState copyWith({
    String? goalId,
    GoalDetailStatus? status,
    Goal? Function()? goal,
    CurrentPlan? Function()? currentPlan,
    GoalDetailTab? tab,
    RankingMetric? metric,
    RankingStatus? rankingStatus,
    GoalRanking? Function()? ranking,
    GoalJoinStatus? join,
    Failure? Function()? failure,
  }) => GoalDetailState(
    today: today,
    goalId: goalId ?? this.goalId,
    status: status ?? this.status,
    goal: goal != null ? goal() : this.goal,
    currentPlan: currentPlan != null ? currentPlan() : this.currentPlan,
    tab: tab ?? this.tab,
    metric: metric ?? this.metric,
    rankingStatus: rankingStatus ?? this.rankingStatus,
    ranking: ranking != null ? ranking() : this.ranking,
    join: join ?? this.join,
    failure: failure != null ? failure() : this.failure,
  );
}
