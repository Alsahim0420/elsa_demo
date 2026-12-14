import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/challenge.dart';
import '../entities/challenge_query.dart';
import '../repositories/challenges_repository.dart';

/// Todos mis retos, también los terminados (Mi Perfil).
class GetMyChallenges extends UseCase<List<Challenge>, NoParams> {
  const GetMyChallenges(this._repository);
  final ChallengesRepository _repository;

  @override
  Future<Result<List<Challenge>>> call(NoParams params) async {
    final byId = <String, Challenge>{};
    String? cursor;
    do {
      final r = await _repository.getChallenges(
        const ChallengeFilter(view: ChallengeView.mine),
        cursor: cursor,
      );
      switch (r) {
        case Err(:final failure):
          return Err(failure);
        case Ok(:final value):
          for (final c in value.items) {
            byId[c.id] = c;
          }
          // Un cursor repetido no debe dejarnos en un ciclo.
          cursor = value.nextCursor == cursor ? null : value.nextCursor;
      }
    } while (cursor != null);
    return Ok([...byId.values]);
  }
}
