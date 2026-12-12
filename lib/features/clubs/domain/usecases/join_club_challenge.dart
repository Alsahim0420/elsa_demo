import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';

/// «Participar» en un reto del club.
class JoinClubChallenge extends UseCase<void, ClubChallenge> {
  const JoinClubChallenge(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<void>> call(ClubChallenge params) =>
      _repository.joinChallenge(params);
}
