part of 'club_benefit_bloc.dart';

enum ClubBenefitLoad { loading, ready, failure }

final class ClubBenefitState {
  const ClubBenefitState({
    this.status = ClubBenefitLoad.loading,
    this.participation = const ClubParticipation(),
  });

  final ClubBenefitLoad status;
  final ClubParticipation participation;

  ClubBenefitState copyWith({
    ClubBenefitLoad? status,
    ClubParticipation? participation,
  }) => ClubBenefitState(
    status: status ?? this.status,
    participation: participation ?? this.participation,
  );
}
