part of 'club_challenge_bloc.dart';

sealed class ClubChallengeDetailPageEvent {
  const ClubChallengeDetailPageEvent();
}

/// Abrir, o «Reintentar».
final class ClubChallengeDetailStarted extends ClubChallengeDetailPageEvent {
  const ClubChallengeDetailStarted(this.challengeId);
  final String challengeId;
}

final class _ClubChallengeDetailChangedElsewhere
    extends ClubChallengeDetailPageEvent {
  const _ClubChallengeDetailChangedElsewhere(this.change);
  final ClubChange change;
}
