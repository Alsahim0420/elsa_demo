part of 'challenge_actions_bloc.dart';

sealed class ChallengeActionsEvent {
  const ChallengeActionsEvent();
}

/// «Participar». [club] es el del reto, si es de uno.
final class ChallengeJoinRequested extends ChallengeActionsEvent {
  const ChallengeJoinRequested(this.challenge, {this.club});
  final Challenge challenge;
  final Club? club;
}

/// «Salir del Reto», ya confirmado.
final class ChallengeLeft extends ChallengeActionsEvent {
  const ChallengeLeft(this.challenge);
  final Challenge challenge;
}

/// «Inscribir mi club».
final class ChallengeClubEnrolled extends ChallengeActionsEvent {
  const ChallengeClubEnrolled(this.challenge, this.club);
  final Challenge challenge;
  final Club club;
}

/// Cerrar antes de tiempo, ya confirmado.
final class ChallengeCloseRequested extends ChallengeActionsEvent {
  const ChallengeCloseRequested(this.challenge, this.club);
  final Challenge challenge;
  final Club? club;
}
