import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/club_failure.dart';
import '../entities/club.dart';
import '../repositories/clubs_repository.dart';
import '../validators/club_validators.dart';

/// Crea un club; quien lo crea queda como administrador.
class CreateClub extends UseCase<Club, ClubDraft> {
  const CreateClub(this._repository);
  final ClubsRepository _repository;

  @override
  Future<Result<Club>> call(ClubDraft params) async {
    if (ClubValidators.name(params.name) != null ||
        ClubValidators.description(params.description) != null ||
        ClubValidators.place(params.city) != null) {
      return const Err(ClubFailure(ClubFailureType.invalid));
    }
    return _repository.createClub(params.trimmed());
  }
}
