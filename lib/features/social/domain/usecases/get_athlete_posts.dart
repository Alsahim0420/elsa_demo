import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/social_page.dart';
import '../repositories/social_repository.dart';

class AthletePostsQuery {
  const AthletePostsQuery(this.athleteId, {this.cursor});
  final String athleteId;
  final String? cursor;
}

/// Publicaciones de una persona que puedo ver.
class GetAthletePosts extends UseCase<PostPage, AthletePostsQuery> {
  const GetAthletePosts(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<PostPage>> call(AthletePostsQuery q) =>
      _repository.getAthletePosts(q.athleteId, cursor: q.cursor);
}
