import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club.dart';
import '../repositories/clubs_repository.dart';

/// Detalle de un club.
class GetClub extends UseCase<Club, String> {
  const GetClub(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<Club>> call(String params) => _repository.getClub(params);
}
