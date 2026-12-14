import '../entities/challenge_change.dart';
import '../repositories/challenges_repository.dart';

/// Cambios de los retos, desde cualquier pantalla.
class WatchChallenges {
  const WatchChallenges(this._repository);
  final ChallengesRepository _repository;

  Stream<ChallengeChange> call() => _repository.changes;
}
