import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';

/// Detalle de un evento del club (CLUB-024).
class GetClubEvent extends UseCase<ClubEvent, String> {
  const GetClubEvent(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<ClubEvent>> call(String params) => _repository.getEvent(params);
}
