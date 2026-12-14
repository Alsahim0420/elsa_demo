import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../clubs/domain/entities/club.dart';
import '../../../clubs/domain/usecases/get_club.dart';
import '../entities/challenge.dart';
import '../entities/challenge_failure.dart';
import '../repositories/challenges_repository.dart';

/// Un reto y, si es de un club, el club: de ahí salen los permisos.
class ChallengeDetail {
  const ChallengeDetail(this.challenge, {this.club});
  final Challenge challenge;
  final Club? club;
}

class GetChallenge extends UseCase<ChallengeDetail, String> {
  const GetChallenge(this._repository, this._getClub);
  final ChallengesRepository _repository;
  final GetClub _getClub;

  @override
  Future<Result<ChallengeDetail>> call(String params) async {
    switch (await _repository.getChallenge(params)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final c):
        final ref = c.club;
        if (ref == null) return Ok(ChallengeDetail(c));
        return switch (await _getClub(ref.id)) {
          Ok(value: final club) => Ok(ChallengeDetail(c, club: club)),
          Err(:final failure) => Err(ChallengeFailure.of(failure)),
        };
    }
  }
}
