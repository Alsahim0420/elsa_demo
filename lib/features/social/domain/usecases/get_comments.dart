import '../../../../core/domain/cursor_page.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_comment.dart';
import '../repositories/social_repository.dart';

class CommentsQuery {
  const CommentsQuery(this.postId, {this.cursor});
  final String postId;
  final String? cursor;
}

/// Comentarios de una publicación, del más antiguo al más nuevo.
class GetComments extends UseCase<CursorPage<PostComment>, CommentsQuery> {
  const GetComments(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<CursorPage<PostComment>>> call(CommentsQuery q) =>
      _repository.getComments(q.postId, cursor: q.cursor);
}
