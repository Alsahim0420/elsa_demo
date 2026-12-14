import '../../../../core/domain/person_ref.dart';
import '../models/challenge_models.dart';

/// Servidor de retos (contrato en docs/arquitectura.md · «Retos»). Lanza
/// `ChallengesException`. La persona viaja solo para el simulador: el
/// backend la toma de la sesión.
abstract interface class ChallengesRemoteDataSource {
  Future<ChallengePageModel> fetchChallenges(ChallengeQueryModel query);
  Future<List<ChallengeModel>> fetchActive();
  Future<List<ChallengeModel>> fetchClubChallenges(String clubId);
  Future<ChallengeModel> fetchChallenge(String id);

  /// Devuelve el reto al día: las actividades de hoy ya cuentan.
  Future<ChallengeModel> join(String id);
  Future<ChallengeModel> leave(String id);

  Future<RankingPageModel> fetchRanking(
    String id,
    PersonRef me, {
    String? cursor,
  });
  Future<List<ClubStandingModel>> fetchClubs(String id);
  Future<void> enrollClub(String id, ChallengeClubModel club);

  Future<ChallengeModel> create(
    ChallengeClubModel club,
    ChallengeRequestModel request,
  );
  Future<ChallengeModel> update(String id, ChallengeRequestModel request);
  Future<ChallengeModel> close(String id);

  /// Idempotente por el id de la actividad. Devuelve los retos que
  /// cambiaron.
  Future<List<ChallengeModel>> addActivity(ChallengeActivityModel activity);
  Future<List<ChallengeModel>> removeActivity(String activityId);

  Future<void> markCelebrated(String id);
}
