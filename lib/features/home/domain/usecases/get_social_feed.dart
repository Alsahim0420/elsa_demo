import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/feed.dart';
import '../repositories/home_repository.dart';

/// Publicaciones del feed social.
class GetSocialFeed extends UseCase<List<SocialPost>, NoParams> {
  const GetSocialFeed(this._repository);
  final HomeRepository _repository;

  @override
  Future<Result<List<SocialPost>>> call(NoParams params) =>
      _repository.getSocialFeed();
}
