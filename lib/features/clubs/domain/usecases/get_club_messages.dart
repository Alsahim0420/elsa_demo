import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';

/// Últimos mensajes del chat del club (CLUB-029).
class GetClubMessages extends UseCase<List<ClubMessage>, String> {
  const GetClubMessages(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<List<ClubMessage>>> call(String params) =>
      _repository.getMessages(params);
}
