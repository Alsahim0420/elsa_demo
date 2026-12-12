import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/social_repository.dart';

class LikeParams {
  const LikeParams(this.postId, {required this.liked});
  final String postId;
  final bool liked;
}

/// Da o quita mi «me gusta» (optimista).
class ToggleLike extends UseCase<void, LikeParams> {
  const ToggleLike(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<void>> call(LikeParams p) =>
      _repository.setLiked(p.postId, p.liked);
}
