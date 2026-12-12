part of 'club_challenge_bloc.dart';

final class ClubChallengeDetailState {
  const ClubChallengeDetailState({
    this.status = ClubItemStatus.loading,
    this.challenge,
    this.club,
  });

  final ClubItemStatus status;
  final ClubChallenge? challenge;
  final Club? club;

  ClubChallengeDetailState copyWith({
    ClubItemStatus? status,
    ClubChallenge? challenge,
    Club? club,
  }) => ClubChallengeDetailState(
    status: status ?? this.status,
    challenge: challenge ?? this.challenge,
    club: club ?? this.club,
  );
}
