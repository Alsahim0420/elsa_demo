import '../../../../core/domain/cursor_page.dart';
import '../../../../core/error/result.dart';
import '../entities/club_content.dart';

/// Contenido de un club: eventos, retos, destacados, chat y beneficio. Los
/// cambios salen por `ClubsRepository.changes`.
abstract interface class ClubContentRepository {
  /// Los próximos, del más cercano al más lejano.
  Future<Result<List<ClubEvent>>> getEvents(String clubId);
  Future<Result<ClubEvent>> getEvent(String eventId);
  Future<Result<ClubEvent>> createEvent(String clubId, ClubEventDraft draft);
  Future<Result<void>> setAttendance(ClubEvent event, ClubAttendance value);

  Future<Result<List<ClubChallenge>>> getChallenges(String clubId);
  Future<Result<ClubChallenge>> getChallenge(String challengeId);
  Future<Result<ClubChallenge>> createChallenge(
    String clubId,
    ClubChallengeDraft draft,
  );
  Future<Result<void>> joinChallenge(ClubChallenge challenge);

  /// Reto de mis clubes en el que participo (Inicio), o `null`.
  Future<Result<ClubChallenge?>> getActiveChallenge();

  Future<Result<CursorPage<ClubHighlight>>> getHighlights(
    String clubId, {
    String? cursor,
  });
  Future<Result<ClubHighlight>> publishHighlight(
    String clubId,
    ClubHighlightDraft draft,
  );

  /// Elegir y subir la foto o la ruta de un destacado.
  Future<Result<String>> pickMedia(ClubHighlightKind kind);

  /// Los últimos, del más antiguo al más nuevo.
  Future<Result<List<ClubMessage>>> getMessages(String clubId);
  Future<Result<ClubMessage>> sendMessage(String clubId, String text);

  Future<Result<ClubParticipation>> getParticipation(String clubId);
}
