part of 'challenge_ranking_bloc.dart';

sealed class ChallengeRankingEvent {
  const ChallengeRankingEvent();
}

/// Abrir, o «Reintentar».
final class ChallengeRankingStarted extends ChallengeRankingEvent {
  const ChallengeRankingStarted(this.challengeId);
  final String challengeId;
}

final class ChallengeRankingMoreRequested extends ChallengeRankingEvent {
  const ChallengeRankingMoreRequested();
}

/// Se compró Pro desde el ranking: se vuelve a pedir, ya completo.
final class ChallengeRankingUnlocked extends ChallengeRankingEvent {
  const ChallengeRankingUnlocked();
}

final class _ChallengeRankingChanged extends ChallengeRankingEvent {
  const _ChallengeRankingChanged();
}
