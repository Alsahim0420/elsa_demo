import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../entities/club_failure.dart';
import '../entities/club_member.dart';
import '../repositories/clubs_repository.dart';
import '../services/club_permissions.dart';

class MemberParams {
  const MemberParams(this.club, this.member);
  final Club club;
  final ClubMember member;
}

/// Expulsa a un miembro.
class RemoveClubMember extends UseCase<void, MemberParams> {
  const RemoveClubMember(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<void>> call(MemberParams params) async {
    if (!ClubPermissions.canRemove(
      params.club,
      params.member,
      myId: _repository.me?.id,
    )) {
      return const Err(ClubFailure(ClubFailureType.forbidden));
    }
    return _repository.removeMember(params.club.id, params.member);
  }
}
