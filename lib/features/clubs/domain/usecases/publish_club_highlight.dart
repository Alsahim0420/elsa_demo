import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../entities/club_content.dart';
import '../entities/club_failure.dart';
import '../repositories/club_content_repository.dart';
import '../services/club_permissions.dart';

class PublishClubHighlightParams {
  const PublishClubHighlightParams(this.club, this.draft);
  final Club club;
  final ClubHighlightDraft draft;
}

/// Publica un destacado (CLUB-032).
class PublishClubHighlight
    extends UseCase<ClubHighlight, PublishClubHighlightParams> {
  const PublishClubHighlight(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<ClubHighlight>> call(PublishClubHighlightParams params) async {
    if (!ClubPermissions.can(params.club, ClubAction.publishHighlight)) {
      return const Err(ClubFailure(ClubFailureType.forbidden));
    }
    return _repository.publishHighlight(params.club.id, params.draft);
  }
}
