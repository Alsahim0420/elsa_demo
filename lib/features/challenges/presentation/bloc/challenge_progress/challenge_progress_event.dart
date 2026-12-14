part of 'challenge_progress_bloc.dart';

sealed class ChallengeProgressEvent {
  const ChallengeProgressEvent();
}

/// Se cerró la celebración: sigue la próxima, si hay.
final class ChallengeCelebrationClosed extends ChallengeProgressEvent {
  const ChallengeCelebrationClosed();
}

final class _ActivityArrived extends ChallengeProgressEvent {
  const _ActivityArrived(this.activity);
  final SyncedActivity activity;
}

final class _SessionChanged extends ChallengeProgressEvent {
  const _SessionChanged(this.session);
  final PlannedSession session;
}

final class _ChallengeChanged extends ChallengeProgressEvent {
  const _ChallengeChanged(this.challenge);
  final Challenge challenge;
}
