import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../repositories/clubs_repository.dart';

/// Los clubes a los que pertenezco.
class GetMyClubs extends UseCase<List<Club>, NoParams> {
  const GetMyClubs(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<List<Club>>> call(NoParams params) => _repository.getMyClubs();
}
