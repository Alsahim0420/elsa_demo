import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../entities/club_failure.dart';
import '../entities/club_member.dart';
import '../repositories/clubs_repository.dart';
import '../services/club_permissions.dart';

/// Solicitudes pendientes (solo administradores).
class GetJoinRequests extends UseCase<List<JoinRequest>, Club> {
  const GetJoinRequests(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<List<JoinRequest>>> call(Club params) async {
    if (!ClubPermissions.can(params, ClubAction.reviewRequests)) {
      return const Err(ClubFailure(ClubFailureType.forbidden));
    }
    return _repository.getRequests(params.id);
  }
}
