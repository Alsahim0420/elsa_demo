import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/social_repository.dart';

class FollowParams {
  const FollowParams(this.athleteId, {required this.following});
  final String athleteId;
  final bool following;
}

/// Sigue o deja de seguir a una persona (optimista).
class SetFollowing extends UseCase<void, FollowParams> {
  const SetFollowing(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<void>> call(FollowParams p) =>
      _repository.setFollowing(p.athleteId, p.following);
}
