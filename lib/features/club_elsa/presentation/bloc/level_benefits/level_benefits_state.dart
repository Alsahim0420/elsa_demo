part of 'level_benefits_bloc.dart';

final class LevelBenefitsState {
  const LevelBenefitsState({
    this.status = ClubStatus.initial,
    this.ride,
    this.claiming = false,
    this.claimedId = 0,
    this.notice,
    this.noticeId = 0,
    this.failure,
  });

  final ClubStatus status;
  final FreeRide? ride;
  final bool claiming;

  /// Sube al reclamar: se abre la hoja con el código.
  final int claimedId;
  final ClubElsaFailureType? notice;
  final int noticeId;
  final ClubElsaFailureType? failure;

  LevelBenefitsState copyWith({
    ClubStatus? status,
    FreeRide? Function()? ride,
    bool? claiming,
    int? claimedId,
    ClubElsaFailureType? Function()? notice,
    int? noticeId,
    ClubElsaFailureType? Function()? failure,
  }) => LevelBenefitsState(
    status: status ?? this.status,
    ride: ride != null ? ride() : this.ride,
    claiming: claiming ?? this.claiming,
    claimedId: claimedId ?? this.claimedId,
    notice: notice != null ? notice() : this.notice,
    noticeId: noticeId ?? this.noticeId,
    failure: failure != null ? failure() : this.failure,
  );
}
