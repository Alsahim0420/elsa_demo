import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/challenge.dart';
import '../entities/challenge_failure.dart';
import '../repositories/challenges_repository.dart';
import '../services/challenge_permissions.dart';

/// «Salir del Reto»: se pierde lo acumulado.
class LeaveChallenge extends UseCase<void, Challenge> {
  LeaveChallenge(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final ChallengesRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<void>> call(Challenge params) async =>
      ChallengePermissions.canLeave(params, _now())
      ? await _repository.leave(params.id)
      : const Err(ChallengeFailure(ChallengeFailureType.closed));
}
