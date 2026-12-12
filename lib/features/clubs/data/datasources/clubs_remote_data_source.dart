import '../../domain/entities/club.dart';
import '../../domain/entities/club_content.dart';
import '../models/club_models.dart';

/// Servidor de clubes (contrato en docs/arquitectura.md · «Clubes»). Lanza
/// `ClubsException`. [me] viaja solo para el simulador: el backend lo toma
/// de la sesión.
abstract interface class ClubsRemoteDataSource {
  Future<List<ClubModel>> fetchMine();
  Future<List<ClubModel>> fetchSuggested();

  /// Clubes en los que estoy más solicitudes pendientes.
  Future<int> countMemberships();
  Future<ClubPageModel> search(String text, {ClubSport? sport, String? cursor});
  Future<ClubModel> fetchClub(String clubId);

  Future<void> join(String clubId, ClubPersonModel me);
  Future<void> cancelRequest(String clubId);
  Future<void> leave(String clubId, ClubPersonModel me);
  Future<ClubModel> createClub(ClubRequestModel request, ClubPersonModel me);
  Future<ClubModel> updateClub(String clubId, ClubRequestModel request);
  Future<void> deleteClub(String clubId);

  Future<ClubMemberPageModel> fetchMembers(
    String clubId,
    ClubPersonModel me, {
    String text = '',
    String? cursor,
  });
  Future<void> changeRole(
    String clubId,
    String personId,
    ClubRole role,
    ClubPersonModel me,
  );
  Future<void> removeMember(String clubId, String personId, ClubPersonModel me);
  Future<List<JoinRequestModel>> fetchRequests(String clubId);
  Future<void> answerRequest(
    String clubId,
    String requestId, {
    required bool accept,
  });
  Future<String> createInvitation(String clubId);

  Future<List<ClubEventModel>> fetchEvents(String clubId);
  Future<ClubEventModel> fetchEvent(String eventId);
  Future<ClubEventModel> createEvent(
    String clubId,
    ClubEventRequestModel request,
  );
  Future<void> setAttendance(
    String eventId,
    ClubAttendance value,
    ClubPersonModel me,
  );

  Future<List<ClubChallengeModel>> fetchChallenges(String clubId);
  Future<ClubChallengeModel> fetchChallenge(String challengeId);
  Future<ClubChallengeModel> createChallenge(
    String clubId,
    ClubChallengeRequestModel request,
  );
  Future<void> joinChallenge(String challengeId);
  Future<ClubChallengeModel?> fetchActiveChallenge();

  Future<ClubHighlightPageModel> fetchHighlights(
    String clubId, {
    String? cursor,
  });
  Future<ClubHighlightModel> publishHighlight(
    String clubId,
    ClubHighlightRequestModel request,
  );

  Future<List<ClubMessageModel>> fetchMessages(String clubId);
  Future<ClubMessageModel> sendMessage(
    String clubId,
    String text,
    ClubPersonModel me,
  );

  Future<ClubParticipationModel> fetchParticipation(String clubId);
}
