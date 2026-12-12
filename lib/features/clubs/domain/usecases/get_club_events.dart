import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';

/// Próximos eventos del club.
class GetClubEvents extends UseCase<List<ClubEvent>, String> {
  const GetClubEvents(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<List<ClubEvent>>> call(String params) =>
      _repository.getEvents(params);
}
