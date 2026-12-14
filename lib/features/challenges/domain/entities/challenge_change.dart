import 'challenge.dart';

/// Cambio que deben reflejar a la vez la lista, el detalle, el ranking, el
/// club e Inicio.
sealed class ChallengeChange {
  const ChallengeChange();
}

/// Nuevo, editado, cerrado, o cambió mi participación o mi avance.
final class ChallengeUpdated extends ChallengeChange {
  const ChallengeUpdated(this.challenge);
  final Challenge challenge;
}

/// El servidor ya tiene otro ranking: entré, salí o sumé.
final class ChallengeRankingChanged extends ChallengeChange {
  const ChallengeRankingChanged(this.challengeId);
  final String challengeId;
}

/// Cambiaron los clubes inscritos.
final class ChallengeClubsChanged extends ChallengeChange {
  const ChallengeClubsChanged(this.challengeId);
  final String challengeId;
}
