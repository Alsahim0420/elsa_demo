import '../../../../core/error/result.dart';
import '../../../clubs/domain/entities/club.dart';
import '../entities/challenge.dart';
import '../entities/challenge_activity.dart';
import '../entities/challenge_change.dart';
import '../entities/challenge_query.dart';
import '../entities/challenge_ranking.dart';

/// Retos de ELSA y de los clubes. Unirse, salir e inscribir un club se ven
/// al instante en [changes] y se revierten si fallan.
abstract interface class ChallengesRepository {
  Stream<ChallengeChange> get changes;

  Future<Result<ChallengePage>> getChallenges(
    ChallengeFilter filter, {
    String? cursor,
  });

  /// Los que están en curso y en los que participo (Inicio).
  Future<Result<List<Challenge>>> getActive();
  Future<Result<List<Challenge>>> getClubChallenges(String clubId);
  Future<Result<Challenge>> getChallenge(String id);

  Future<Result<void>> join(String id);
  Future<Result<void>> leave(String id);

  Future<Result<ChallengeRankingPage>> getRanking(String id, {String? cursor});
  Future<Result<List<ClubStandingRow>>> getClubs(String id);
  Future<Result<void>> enrollClub(String id, ClubRef club);

  Future<Result<Challenge>> create(Club club, ChallengeDraft draft);
  Future<Result<Challenge>> update(String id, ChallengeDraft draft);
  Future<Result<void>> close(String id);

  /// Suma [activity] a los retos en los que cuente. Si no se puede enviar,
  /// queda pendiente y se reintenta con la siguiente carga.
  Future<Result<void>> record(ChallengeActivity activity);

  /// Deja de contar (p. ej. se deshizo una sesión).
  Future<Result<void>> forget(String activityId);

  Future<Result<void>> markCelebrated(String id);
}
