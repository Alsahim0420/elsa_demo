part of 'goal_detail_bloc.dart';

sealed class GoalDetailEvent {
  const GoalDetailEvent();
}

/// Carga el objetivo (también «Reintentar»).
final class GoalDetailStarted extends GoalDetailEvent {
  const GoalDetailStarted(this.goalId);
  final String goalId;
}

/// «Información» / «Ver ranking».
final class GoalDetailTabChanged extends GoalDetailEvent {
  const GoalDetailTabChanged(this.tab);
  final GoalDetailTab tab;
}

/// «Distancia» / «Desnivel» del ranking.
final class GoalDetailMetricChanged extends GoalDetailEvent {
  const GoalDetailMetricChanged(this.metric);
  final RankingMetric metric;
}

/// «Unirse al Objetivo».
final class GoalDetailJoinPressed extends GoalDetailEvent {
  const GoalDetailJoinPressed();
}

/// «Reemplazar y seguir».
final class GoalDetailJoinConfirmed extends GoalDetailEvent {
  const GoalDetailJoinConfirmed();
}

/// «Cancelar» o cerrar el aviso de reemplazo.
final class GoalDetailJoinCancelled extends GoalDetailEvent {
  const GoalDetailJoinCancelled();
}
