import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/challenges_repository.dart';

/// La celebración de este reto ya se vio: no vuelve a salir.
class MarkCelebrated extends UseCase<void, String> {
  const MarkCelebrated(this._repository);
  final ChallengesRepository _repository;

  @override
  Future<Result<void>> call(String params) =>
      _repository.markCelebrated(params);
}
