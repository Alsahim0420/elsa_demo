part of 'club_benefit_bloc.dart';

enum ClubBenefitLoad { loading, ready, failure }

final class ClubBenefitState {
  const ClubBenefitState({
    this.status = ClubBenefitLoad.loading,
    this.participation = const ClubParticipation(),
    this.events = const [],
  });

  final ClubBenefitLoad status;
  final ClubParticipation participation;

  /// Los eventos pasados del club a los que fui.
  final List<Event> events;

  ClubBenefitState copyWith({
    ClubBenefitLoad? status,
    ClubParticipation? participation,
    List<Event>? events,
  }) => ClubBenefitState(
    status: status ?? this.status,
    participation: participation ?? this.participation,
    events: events ?? this.events,
  );
}
