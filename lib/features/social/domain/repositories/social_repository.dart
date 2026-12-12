import '../../../../core/domain/person_ref.dart';
import '../../../../core/domain/cursor_page.dart';
import '../../../../core/error/result.dart';
import '../../../profile/domain/entities/profile.dart';
import '../entities/athlete.dart';
import '../entities/post_comment.dart';
import '../entities/report_reason.dart';
import '../entities/social_change.dart';
import '../entities/social_page.dart';
import '../entities/social_post.dart';

/// Feed social, comentarios, seguimiento y moderación.
///
/// Me gusta, comentar, seguir, borrar, ocultar y bloquear son optimistas:
/// el cambio se publica en [changes] al instante y, si el servidor falla, se
/// publica la vuelta atrás y se devuelve `Err`.
abstract interface class SocialRepository {
  Stream<SocialChange> get changes;

  /// La persona con sesión (`null` sin perfil cargado).
  PersonRef? get me;

  Future<Result<PostPage>> getFeed({
    FeedFilter filter = FeedFilter.all,
    String? cursor,
  });
  Future<Result<PostPage>> getMyPosts({String? cursor});
  Future<Result<PostPage>> getAthletePosts(String athleteId, {String? cursor});
  Future<Result<SocialPost>> getPost(String postId);

  Future<Result<void>> setLiked(String postId, bool liked);
  Future<Result<SocialPost>> createPost(PostDraft draft);
  Future<Result<void>> setVisibility(String postId, ActivityVisibility value);
  Future<Result<void>> deletePost(String postId);
  Future<Result<void>> setHidden(String postId, bool hidden);

  /// Elige una foto para publicar; devuelve su dirección.
  Future<Result<String>> pickPhoto();

  Future<Result<CursorPage<PostComment>>> getComments(
    String postId, {
    String? cursor,
  });
  Future<Result<PostComment>> addComment(String postId, String text);
  Future<Result<void>> deleteComment(String postId, String commentId);

  Future<Result<Athlete>> getAthlete(String athleteId);
  Future<Result<List<Athlete>>> getSuggestedAthletes();
  Future<Result<List<Athlete>>> searchAthletes(String query);
  Future<Result<void>> setFollowing(String athleteId, bool following);
  Future<Result<SocialCounts>> getMyCounts();

  Future<Result<void>> reportPost(String postId, ReportReason reason);
  Future<Result<void>> blockAthlete(String athleteId);
}
