import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/social_repository.dart';

class HideParams {
  const HideParams(this.postId, {required this.hidden});
  final String postId;
  final bool hidden;
}

/// Oculta una publicación de mi feed, o la trae de vuelta («Deshacer»).
class SetPostHidden extends UseCase<void, HideParams> {
  const SetPostHidden(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<void>> call(HideParams p) =>
      _repository.setHidden(p.postId, p.hidden);
}
