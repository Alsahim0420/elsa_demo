part of 'points_history_bloc.dart';

sealed class PointsHistoryEvent {
  const PointsHistoryEvent();
}

final class PointsHistoryStarted extends PointsHistoryEvent {
  const PointsHistoryStarted();
}

final class PointsHistoryFilterChanged extends PointsHistoryEvent {
  const PointsHistoryFilterChanged(this.filter);
  final MovementFilter filter;
}

/// «Cargar más».
final class PointsHistoryMoreRequested extends PointsHistoryEvent {
  const PointsHistoryMoreRequested();
}
