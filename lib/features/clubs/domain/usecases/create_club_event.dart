import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../entities/club_content.dart';
import '../entities/club_failure.dart';
import '../repositories/club_content_repository.dart';
import '../services/club_permissions.dart';

class CreateClubEventParams {
  const CreateClubEventParams(this.club, this.draft);
  final Club club;
  final ClubEventDraft draft;
}

/// Crea un evento del club (CLUB-030).
class CreateClubEvent extends UseCase<ClubEvent, CreateClubEventParams> {
  const CreateClubEvent(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<ClubEvent>> call(CreateClubEventParams params) async {
    if (!ClubPermissions.can(params.club, ClubAction.createEvent)) {
      return const Err(ClubFailure(ClubFailureType.forbidden));
    }
    return _repository.createEvent(params.club.id, params.draft);
  }
}
