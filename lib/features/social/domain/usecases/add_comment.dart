import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/post_comment.dart';
import '../entities/social_failure.dart';
import '../repositories/social_repository.dart';
import '../validators/social_validators.dart';

class NewComment {
  const NewComment(this.postId, this.text);
  final String postId;
  final String text;
}

/// Comenta una publicación (valida el texto antes de enviarlo).
class AddComment extends UseCase<PostComment, NewComment> {
  const AddComment(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<PostComment>> call(NewComment p) async =>
      SocialValidators.comment(p.text) != null
      ? const Err(SocialFailure(SocialFailureType.invalid))
      : _repository.addComment(p.postId, p.text.trim());
}
