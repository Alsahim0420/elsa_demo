part of 'missed_points_bloc.dart';

final class MissedPointsState {
  const MissedPointsState({
    this.status = ClubStatus.initial,
    this.month,
    this.data,
    this.failure,
  });

  final ClubStatus status;
  final DateTime? month;
  final MissedPointsMonth? data;
  final ClubElsaFailureType? failure;

  MissedPointsState copyWith({
    ClubStatus? status,
    DateTime? Function()? month,
    MissedPointsMonth? Function()? data,
    ClubElsaFailureType? Function()? failure,
  }) => MissedPointsState(
    status: status ?? this.status,
    month: month != null ? month() : this.month,
    data: data != null ? data() : this.data,
    failure: failure != null ? failure() : this.failure,
  );
}
