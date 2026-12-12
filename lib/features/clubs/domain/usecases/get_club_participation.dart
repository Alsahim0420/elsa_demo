import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';

/// Mis eventos con el club y el beneficio (CLUB-034).
class GetClubParticipation extends UseCase<ClubParticipation, String> {
  const GetClubParticipation(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<ClubParticipation>> call(String params) =>
      _repository.getParticipation(params);
}
