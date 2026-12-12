import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../entities/club_failure.dart';
import '../entities/club_member.dart';
import '../repositories/clubs_repository.dart';
import '../services/club_permissions.dart';

class MemberRoleParams {
  const MemberRoleParams(this.club, this.member, this.role);
  final Club club;
  final ClubMember member;
  final ClubRole role;
}

/// Hace administrador a alguien o le quita el rol.
class ChangeMemberRole extends UseCase<void, MemberRoleParams> {
  const ChangeMemberRole(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<void>> call(MemberRoleParams params) async {
    if (!ClubPermissions.canChangeRole(params.club, params.member)) {
      return Err(
        ClubFailure(
          params.club.isSoleAdmin
              ? ClubFailureType.soleAdmin
              : ClubFailureType.forbidden,
        ),
      );
    }
    return _repository.changeRole(params.club.id, params.member, params.role);
  }
}
