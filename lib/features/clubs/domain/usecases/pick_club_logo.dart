import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/clubs_repository.dart';

/// Elegir el logo del club (aún no disponible).
class PickClubLogo extends UseCase<String, NoParams> {
  const PickClubLogo(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<String>> call(NoParams params) => _repository.pickLogo();
}
