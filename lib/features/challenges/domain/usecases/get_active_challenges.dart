import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/challenge.dart';
import '../repositories/challenges_repository.dart';

/// Retos en curso en los que participo (CLUB-021).
class GetActiveChallenges extends UseCase<List<Challenge>, NoParams> {
  const GetActiveChallenges(this._repository);
  final ChallengesRepository _repository;

  @override
  Future<Result<List<Challenge>>> call(NoParams params) =>
      _repository.getActive();
}
