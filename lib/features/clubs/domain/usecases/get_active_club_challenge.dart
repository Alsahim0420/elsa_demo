import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';

/// Reto de mis clubes en el que participo (Inicio), o `null`.
class GetActiveClubChallenge extends UseCase<ClubChallenge?, NoParams> {
  const GetActiveClubChallenge(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<ClubChallenge?>> call(NoParams params) =>
      _repository.getActiveChallenge();
}
