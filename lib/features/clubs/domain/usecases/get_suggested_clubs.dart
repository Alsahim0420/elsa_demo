import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../repositories/clubs_repository.dart';

/// «Clubes sugeridos» (CLUB-022).
class GetSuggestedClubs extends UseCase<List<Club>, NoParams> {
  const GetSuggestedClubs(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<List<Club>>> call(NoParams params) =>
      _repository.getSuggestedClubs();
}
