import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../entities/club_content.dart';
import '../entities/club_failure.dart';
import '../repositories/club_content_repository.dart';
import '../services/club_permissions.dart';

class CreateClubChallengeParams {
  const CreateClubChallengeParams(this.club, this.draft);
  final Club club;
  final ClubChallengeDraft draft;
}

/// Crea un reto del club (CLUB-031).
class CreateClubChallenge
    extends UseCase<ClubChallenge, CreateClubChallengeParams> {
  const CreateClubChallenge(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<ClubChallenge>> call(CreateClubChallengeParams params) async {
    if (!ClubPermissions.can(params.club, ClubAction.createChallenge)) {
      return const Err(ClubFailure(ClubFailureType.forbidden));
    }
    return _repository.createChallenge(params.club.id, params.draft);
  }
}
