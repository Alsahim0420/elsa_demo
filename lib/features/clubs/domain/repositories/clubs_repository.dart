import '../../../../core/domain/cursor_page.dart';
import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../entities/club.dart';
import '../entities/club_change.dart';
import '../entities/club_member.dart';

/// Clubes, miembros y solicitudes. Unirse, salir, aprobar y cambiar de rol
/// se ven al instante en [changes] y se revierten si fallan.
abstract interface class ClubsRepository {
  Stream<ClubChange> get changes;

  /// La persona con sesión (`null` si el perfil no ha cargado).
  PersonRef? get me;

  Future<Result<List<Club>>> getMyClubs();
  Future<Result<List<Club>>> getSuggestedClubs();

  /// Clubes en los que estoy más solicitudes pendientes (límite del plan).
  Future<Result<int>> countMemberships();
  Future<Result<CursorPage<Club>>> searchClubs(
    String text, {
    ClubSport? sport,
    String? cursor,
  });
  Future<Result<Club>> getClub(String clubId);

  /// Entra (público) o pide entrada (privado).
  Future<Result<void>> join(String clubId);
  Future<Result<void>> cancelRequest(String clubId);
  Future<Result<void>> leave(String clubId);

  Future<Result<Club>> createClub(ClubDraft draft);
  Future<Result<Club>> updateClub(String clubId, ClubDraft draft);
  Future<Result<void>> deleteClub(String clubId);

  Future<Result<CursorPage<ClubMember>>> getMembers(
    String clubId, {
    String text = '',
    String? cursor,
  });
  Future<Result<void>> changeRole(
    String clubId,
    ClubMember member,
    ClubRole role,
  );
  Future<Result<void>> removeMember(String clubId, ClubMember member);

  Future<Result<List<JoinRequest>>> getRequests(String clubId);
  Future<Result<void>> answerRequest(
    String clubId,
    JoinRequest request, {
    required bool accept,
  });

  Future<Result<ClubInvitation>> createInvitation(String clubId);

  /// Elegir y subir el logo. Hoy: `mediaUnavailable`.
  Future<Result<String>> pickLogo();
}
