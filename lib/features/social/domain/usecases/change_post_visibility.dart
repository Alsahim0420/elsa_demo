import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/profile.dart';
import '../repositories/social_repository.dart';

class VisibilityParams {
  const VisibilityParams(this.postId, this.visibility);
  final String postId;
  final ActivityVisibility visibility;
}

/// Cambia quién ve una publicación mía (FEED-014).
class ChangePostVisibility extends UseCase<void, VisibilityParams> {
  const ChangePostVisibility(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<void>> call(VisibilityParams p) =>
      _repository.setVisibility(p.postId, p.visibility);
}
