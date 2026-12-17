part of 'missed_points_bloc.dart';

sealed class MissedPointsEvent {
  const MissedPointsEvent();
}

/// Carga el mes actual.
final class MissedPointsStarted extends MissedPointsEvent {
  const MissedPointsStarted();
}

/// «Ver el cálculo de noviembre».
final class MissedPointsMonthChanged extends MissedPointsEvent {
  const MissedPointsMonthChanged(this.month);
  final DateTime month;
}
