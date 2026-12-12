import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/athlete.dart';
import '../repositories/social_repository.dart';

/// «Descubrir deportistas»: los sugeridos, o los que coinciden con lo que se
/// escribe.
class FindAthletes extends UseCase<List<Athlete>, String> {
  const FindAthletes(this._repository);
  final SocialRepository _repository;

  @override
  Future<Result<List<Athlete>>> call(String query) {
    final q = query.trim();
    return q.isEmpty
        ? _repository.getSuggestedAthletes()
        : _repository.searchAthletes(q);
  }
}
