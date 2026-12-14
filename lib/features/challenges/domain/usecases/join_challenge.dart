import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../clubs/domain/entities/club.dart';
import '../entities/challenge.dart';
import '../entities/challenge_failure.dart';
import '../repositories/challenges_repository.dart';
import '../services/challenge_permissions.dart';

class JoinChallengeParams {
  const JoinChallengeParams(this.challenge, {this.club});
  final Challenge challenge;
  final Club? club;
}

/// «Participar». Lo que se sabe que no se puede no se envía.
class JoinChallenge extends UseCase<void, JoinChallengeParams> {
  JoinChallenge(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final ChallengesRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<void>> call(
    JoinChallengeParams params,
  ) async => switch (ChallengePermissions.joinBlock(
    params.challenge,
    _now(),
    club: params.club,
  )) {
    null => await _repository.join(params.challenge.id),
    JoinBlock.alreadyIn => const Ok(null),
    JoinBlock.over => const Err(ChallengeFailure(ChallengeFailureType.closed)),
    JoinBlock.full => const Err(ChallengeFailure(ChallengeFailureType.full)),
    JoinBlock.membersOnly => const Err(
      ChallengeFailure(ChallengeFailureType.forbidden),
    ),
  };
}
