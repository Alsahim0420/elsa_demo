import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/challenge.dart';
import '../repositories/challenges_repository.dart';

/// Retos de un club (CLUB-023).
class GetClubChallenges extends UseCase<List<Challenge>, String> {
  const GetClubChallenges(this._repository);
  final ChallengesRepository _repository;

  @override
  Future<Result<List<Challenge>>> call(String params) =>
      _repository.getClubChallenges(params);
}
