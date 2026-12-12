import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../entities/club_failure.dart';
import '../repositories/clubs_repository.dart';
import '../services/club_permissions.dart';
import '../validators/club_validators.dart';

class UpdateClubParams {
  const UpdateClubParams(this.club, this.draft);
  final Club club;
  final ClubDraft draft;
}

/// Edita los datos del club.
class UpdateClub extends UseCase<Club, UpdateClubParams> {
  const UpdateClub(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<Club>> call(UpdateClubParams params) async {
    if (!ClubPermissions.can(params.club, ClubAction.edit)) {
      return const Err(ClubFailure(ClubFailureType.forbidden));
    }
    if (ClubValidators.name(params.draft.name) != null ||
        ClubValidators.description(params.draft.description) != null ||
        ClubValidators.place(params.draft.city) != null) {
      return const Err(ClubFailure(ClubFailureType.invalid));
    }
    return _repository.updateClub(params.club.id, params.draft.trimmed());
  }
}
