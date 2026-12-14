import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../clubs/domain/entities/club.dart';
import '../entities/challenge.dart';
import '../entities/challenge_failure.dart';
import '../repositories/challenges_repository.dart';
import '../services/challenge_permissions.dart';

class CloseChallengeParams {
  const CloseChallengeParams(this.challenge, this.club);
  final Challenge challenge;
  final Club? club;
}

/// Cierra un reto del club antes de que termine (propuesto).
class CloseChallenge extends UseCase<void, CloseChallengeParams> {
  CloseChallenge(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final ChallengesRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<void>> call(CloseChallengeParams params) async =>
      ChallengePermissions.canManage(
        params.challenge,
        _now(),
        club: params.club,
      )
      ? await _repository.close(params.challenge.id)
      : const Err(ChallengeFailure(ChallengeFailureType.forbidden));
}
