import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_failure.dart';
import '../entities/club.dart';
import '../entities/club_member.dart';
import '../repositories/clubs_repository.dart';
import '../services/club_permissions.dart';

/// Enlace para invitar al club.
class InviteToClub extends UseCase<ClubInvitation, Club> {
  const InviteToClub(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<ClubInvitation>> call(Club params) async {
    if (!ClubPermissions.can(params, ClubAction.invite)) {
      return const Err(ClubFailure(ClubFailureType.forbidden));
    }
    return _repository.createInvitation(params.id);
  }
}
