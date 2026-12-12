import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';

/// Detalle de un reto del club (RET-010 y 014).
class GetClubChallenge extends UseCase<ClubChallenge, String> {
  const GetClubChallenge(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<ClubChallenge>> call(String params) =>
      _repository.getChallenge(params);
}
