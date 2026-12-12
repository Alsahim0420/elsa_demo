import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/report_reason.dart';
import '../../domain/entities/social_page.dart';
import '../models/social_models.dart';

/// API social. Lanza `SocialException`.
///
/// Las listas usan cursor opaco: se pide la página siguiente con el
/// `next_cursor` de la anterior; sin él no hay más. El servidor sabe quién
/// soy por el token y ya filtra por visibilidad, bloqueos y ocultas. [me]
/// solo lo necesita el servidor simulado para firmar lo mío.
abstract interface class SocialRemoteDataSource {
  /// Publicaciones de la gente que sigo, de la más nueva a la más antigua.
  Future<PostPageModel> fetchFeed(FeedFilter filter, {String? cursor});

  Future<PostPageModel> fetchMyPosts(PostAuthorModel me, {String? cursor});
  Future<PostPageModel> fetchAthletePosts(String athleteId, {String? cursor});
  Future<SocialPostModel> fetchPost(String postId);

  Future<void> setLiked(String postId, {required bool liked});
  Future<SocialPostModel> createPost(
    PostAuthorModel me,
    CreatePostRequestModel request,
  );
  Future<void> setVisibility(String postId, ActivityVisibility visibility);
  Future<void> deletePost(String postId);
  Future<void> setHidden(String postId, {required bool hidden});

  /// De la más antigua a la más nueva.
  Future<CommentPageModel> fetchComments(String postId, {String? cursor});
  Future<PostCommentModel> addComment(
    PostAuthorModel me,
    String postId,
    String text,
  );
  Future<void> deleteComment(String postId, String commentId);

  Future<AthleteModel> fetchAthlete(String athleteId);
  Future<List<AthleteModel>> fetchSuggested();
  Future<List<AthleteModel>> search(String query);
  Future<void> setFollowing(String athleteId, {required bool following});
  Future<SocialCountsModel> fetchMyCounts();

  Future<void> report(String postId, ReportReason reason);
  Future<void> block(String athleteId);
}
