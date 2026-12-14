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

/// «Quiero ser Premium» en la hoja del ranking: lo activa y lo muestra
/// completo.
final class ChallengePremiumAccepted extends ChallengeRankingEvent {
  const ChallengePremiumAccepted();
}

final class _ChallengeRankingChanged extends ChallengeRankingEvent {
  const _ChallengeRankingChanged();
}
