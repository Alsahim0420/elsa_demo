import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/social_post.dart';
import '../repositories/social_repository.dart';

/// Una publicación; `notFound` si se borró o ya no puedo verla.
class GetPost extends UseCase<SocialPost, String> {
  const GetPost(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<SocialPost>> call(String postId) => _repository.getPost(postId);
}
