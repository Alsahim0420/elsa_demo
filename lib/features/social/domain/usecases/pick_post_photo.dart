import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/social_repository.dart';

/// Elige una foto para la publicación.
class PickPostPhoto extends UseCase<String, NoParams> {
  const PickPostPhoto(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<String>> call(NoParams _) => _repository.pickPhoto();
}
