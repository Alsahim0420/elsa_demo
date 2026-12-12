import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../entities/club_failure.dart';
import '../entities/club_member.dart';
import '../repositories/clubs_repository.dart';
import '../services/club_permissions.dart';

class AnswerRequestParams {
  const AnswerRequestParams(this.club, this.request, {required this.accept});
  final Club club;
  final JoinRequest request;
  final bool accept;
}

/// Acepta o rechaza una solicitud.
class AnswerJoinRequest extends UseCase<void, AnswerRequestParams> {
  const AnswerJoinRequest(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<void>> call(AnswerRequestParams params) async {
    if (!ClubPermissions.can(params.club, ClubAction.reviewRequests)) {
      return const Err(ClubFailure(ClubFailureType.forbidden));
    }
    return _repository.answerRequest(
      params.club.id,
      params.request,
      accept: params.accept,
    );
  }
}
