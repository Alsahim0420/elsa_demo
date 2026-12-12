import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/social_page.dart';
import '../repositories/social_repository.dart';

class FeedQuery {
  const FeedQuery({this.filter = FeedFilter.all, this.cursor});
  final FeedFilter filter;
  final String? cursor;
}

/// Una página del feed social. Sin cursor, la primera.
class GetFeedPage extends UseCase<PostPage, FeedQuery> {
  const GetFeedPage(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<PostPage>> call(FeedQuery q) =>
      _repository.getFeed(filter: q.filter, cursor: q.cursor);
}
