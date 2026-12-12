import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/social_repository.dart';

/// Bloquea a una persona: su contenido desaparece al instante.
class BlockAthlete extends UseCase<void, String> {
  const BlockAthlete(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<void>> call(String athleteId) =>
      _repository.blockAthlete(athleteId);
}
