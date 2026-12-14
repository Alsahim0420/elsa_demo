part of 'challenge_detail_bloc.dart';

sealed class ChallengeDetailEvent {
  const ChallengeDetailEvent();
}

/// Abrir, o «Reintentar».
final class ChallengeDetailStarted extends ChallengeDetailEvent {
  const ChallengeDetailStarted(this.challengeId, {this.tab});
  final String challengeId;
  final ChallengeTab? tab;
}

final class ChallengeTabSelected extends ChallengeDetailEvent {
  const ChallengeTabSelected(this.tab);
  final ChallengeTab tab;
}

final class ChallengeClubsRetried extends ChallengeDetailEvent {
  const ChallengeClubsRetried();
}

/// «Sincronizar actividades».
final class ChallengeSyncRequested extends ChallengeDetailEvent {
  const ChallengeSyncRequested();
}

final class _ChallengeDetailChanged extends ChallengeDetailEvent {
  const _ChallengeDetailChanged(this.change);
  final ChallengeChange change;
}

/// Cambió mi relación con el club del reto.
final class _ChallengeClubChanged extends ChallengeDetailEvent {
  const _ChallengeClubChanged(this.club);
  final Club club;
}
