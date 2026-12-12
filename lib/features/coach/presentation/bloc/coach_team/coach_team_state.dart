part of 'coach_team_bloc.dart';

enum CoachTeamStatus { loading, ready, failure }

final class CoachTeamState {
  const CoachTeamState({
    this.status = CoachTeamStatus.loading,
    this.agents = const [],
  });

  final CoachTeamStatus status;
  final List<CoachAgent> agents;

  CoachTeamState copyWith({
    CoachTeamStatus? status,
    List<CoachAgent>? agents,
  }) => CoachTeamState(
    status: status ?? this.status,
    agents: agents ?? this.agents,
  );
}
