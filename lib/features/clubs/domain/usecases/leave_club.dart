import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_failure.dart';
import '../entities/club.dart';
import '../repositories/clubs_repository.dart';
import '../services/club_permissions.dart';

/// Salir de un club. El único administrador no puede (CLUB-028).
class LeaveClub extends UseCase<void, Club> {
  const LeaveClub(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<void>> call(Club params) async {
    if (!ClubPermissions.can(params, ClubAction.leave)) {
      return const Err(ClubFailure(ClubFailureType.forbidden));
    }
    if (params.isSoleAdmin) {
      return const Err(ClubFailure(ClubFailureType.soleAdmin));
    }
    return _repository.leave(params.id);
  }
}
