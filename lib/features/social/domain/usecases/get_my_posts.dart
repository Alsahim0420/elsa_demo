import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/social_page.dart';
import '../repositories/social_repository.dart';

/// «Mi feed»: mis publicaciones. El parámetro es el cursor.
class GetMyPosts extends UseCase<PostPage, String?> {
  const GetMyPosts(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<PostPage>> call(String? cursor) =>
      _repository.getMyPosts(cursor: cursor);
}
