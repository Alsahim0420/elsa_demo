import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/social_repository.dart';

class CommentRef {
  const CommentRef(this.postId, this.commentId);
  final String postId;
  final String commentId;
}

/// Borra un comentario mío.
class DeleteComment extends UseCase<void, CommentRef> {
  const DeleteComment(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<void>> call(CommentRef p) =>
      _repository.deleteComment(p.postId, p.commentId);
}
