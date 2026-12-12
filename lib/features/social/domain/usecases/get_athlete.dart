import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/athlete.dart';
import '../repositories/social_repository.dart';

/// Perfil público de una persona.
class GetAthlete extends UseCase<Athlete, String> {
  const GetAthlete(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<Athlete>> call(String athleteId) =>
      _repository.getAthlete(athleteId);
}
