import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/social_repository.dart';

/// Borra una publicación mía (optimista).
class DeletePost extends UseCase<void, String> {
  const DeletePost(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<void>> call(String postId) => _repository.deletePost(postId);
}
