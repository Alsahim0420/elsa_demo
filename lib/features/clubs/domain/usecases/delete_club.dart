import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_failure.dart';
import '../entities/club.dart';
import '../repositories/clubs_repository.dart';
import '../services/club_permissions.dart';

/// Elimina el club (solo su único administrador).
class DeleteClub extends UseCase<void, Club> {
  const DeleteClub(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<void>> call(Club params) async {
    if (!ClubPermissions.can(params, ClubAction.delete)) {
      return const Err(ClubFailure(ClubFailureType.forbidden));
    }
    return _repository.deleteClub(params.id);
  }
}
