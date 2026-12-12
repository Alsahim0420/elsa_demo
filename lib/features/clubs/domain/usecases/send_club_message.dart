import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_failure.dart';
import '../entities/club_content.dart';
import '../repositories/club_content_repository.dart';
import '../validators/club_validators.dart';

class SendClubMessageParams {
  const SendClubMessageParams(this.clubId, this.text);
  final String clubId;
  final String text;
}

/// Envía un mensaje al chat del club.
class SendClubMessage extends UseCase<ClubMessage, SendClubMessageParams> {
  const SendClubMessage(this._repository);
  final ClubContentRepository _repository;

  @override
  Future<Result<ClubMessage>> call(SendClubMessageParams params) async {
    if (ClubValidators.text(params.text) != null) {
      return const Err(ClubFailure(ClubFailureType.invalid));
    }
    return _repository.sendMessage(params.clubId, params.text.trim());
  }
}
