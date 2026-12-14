import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../clubs/domain/entities/club.dart';
import '../../../clubs/domain/usecases/get_club.dart';
import '../entities/challenge.dart';
import '../entities/challenge_failure.dart';
import '../repositories/challenges_repository.dart';
import '../services/challenge_permissions.dart';

class SaveChallengeParams {
  const SaveChallengeParams(this.clubId, this.draft, {this.editing});
  final String clubId;
  final ChallengeDraft draft;

  /// `null`: crear.
  final Challenge? editing;
}

/// Crea o edita un reto del club (CLUB-031). El club se pide al guardar: el
/// rol pudo cambiar mientras se escribía.
class SaveChallenge extends UseCase<Challenge, SaveChallengeParams> {
  SaveChallenge(this._repository, this._getClub, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final ChallengesRepository _repository;
  final GetClub _getClub;
  final DateTime Function() _now;

  @override
  Future<Result<Challenge>> call(SaveChallengeParams params) async {
    final Club club;
    switch (await _getClub(params.clubId)) {
      case Err(:final failure):
        return Err(ChallengeFailure.of(failure));
      case Ok(:final value):
        club = value;
    }
    final editing = params.editing;
    final allowed = editing == null
        ? ChallengePermissions.canCreate(club)
        : ChallengePermissions.canManage(editing, _now(), club: club);
    if (!allowed) {
      return const Err(ChallengeFailure(ChallengeFailureType.forbidden));
    }
    return editing == null
        ? _repository.create(club, params.draft)
        : _repository.update(editing.id, params.draft);
  }
}
