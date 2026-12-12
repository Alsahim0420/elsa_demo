import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';

/// Elegir la foto o la ruta de un destacado (aún no disponible).
class PickClubMedia extends UseCase<String, ClubHighlightKind> {
  const PickClubMedia(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<String>> call(ClubHighlightKind params) =>
      _repository.pickMedia(params);
}
