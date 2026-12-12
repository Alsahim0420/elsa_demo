part of 'coach_team_bloc.dart';

sealed class CoachTeamEvent {
  const CoachTeamEvent();
}

final class CoachTeamStarted extends CoachTeamEvent {
  const CoachTeamStarted();
}

final class CoachTeamRetried extends CoachTeamEvent {
  const CoachTeamRetried();
}
