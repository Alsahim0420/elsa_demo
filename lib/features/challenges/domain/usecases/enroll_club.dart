import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../clubs/domain/entities/club.dart';
import '../entities/challenge.dart';
import '../entities/challenge_failure.dart';
import '../repositories/challenges_repository.dart';
import '../services/challenge_permissions.dart';

class EnrollClubParams {
  const EnrollClubParams(this.challenge, this.club);
  final Challenge challenge;
  final Club club;
}

/// «Inscribir mi club» (RET-009).
class EnrollClub extends UseCase<void, EnrollClubParams> {
  EnrollClub(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final ChallengesRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<void>> call(EnrollClubParams params) async =>
      ChallengePermissions.canEnroll(params.challenge, params.club, _now())
      ? await _repository.enrollClub(params.challenge.id, params.club.ref)
      : const Err(ChallengeFailure(ChallengeFailureType.forbidden));
}
