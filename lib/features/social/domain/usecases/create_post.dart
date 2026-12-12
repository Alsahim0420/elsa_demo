import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/social_failure.dart';
import '../entities/social_post.dart';
import '../repositories/social_repository.dart';
import '../validators/social_validators.dart';

/// Publica una actividad o un texto (valida antes de enviarlo).
class CreatePost extends UseCase<SocialPost, PostDraft> {
  const CreatePost(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<SocialPost>> call(PostDraft draft) async {
    final bad =
        (draft.isActivity && SocialValidators.title(draft.title) != null) ||
        SocialValidators.text(draft.text, optional: draft.isActivity) != null;
    if (bad) return const Err(SocialFailure(SocialFailureType.invalid));
    return _repository.createPost(
      draft.copyWith(title: draft.title.trim(), text: draft.text.trim()),
    );
  }
}
