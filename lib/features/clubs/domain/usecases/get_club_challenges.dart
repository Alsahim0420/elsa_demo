import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';

/// Retos del club.
class GetClubChallenges extends UseCase<List<ClubChallenge>, String> {
  const GetClubChallenges(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<List<ClubChallenge>>> call(String params) =>
      _repository.getChallenges(params);
}
