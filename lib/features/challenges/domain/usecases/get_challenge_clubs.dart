import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../clubs/domain/entities/club.dart';
import '../../../clubs/domain/usecases/get_my_clubs.dart';
import '../entities/challenge.dart';
import '../entities/challenge_ranking.dart';
import '../repositories/challenges_repository.dart';
import '../services/challenge_permissions.dart';

/// Clubes inscritos y los míos que puedo inscribir.
class ChallengeClubs {
  const ChallengeClubs({this.rows = const [], this.enrollable = const []});
  final List<ClubStandingRow> rows;
  final List<Club> enrollable;
}

/// Pestaña «Clubes» del reto (RET-009).
class GetChallengeClubs extends UseCase<ChallengeClubs, Challenge> {
  GetChallengeClubs(
    this._repository,
    this._getMyClubs, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;
  final ChallengesRepository _repository;
  final GetMyClubs _getMyClubs;
  final DateTime Function() _now;

  @override
  Future<Result<ChallengeClubs>> call(Challenge params) async {
    switch (await _repository.getClubs(params.id)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final rows):
        // Sin mis clubes la lista sirve igual; solo falta el botón.
        final mine = switch (await _getMyClubs(const NoParams())) {
          Ok(:final value) => value,
          Err() => const <Club>[],
        };
        final inside = {for (final r in rows) r.club.id};
        return Ok(
          ChallengeClubs(
            rows: rows,
            enrollable: [
              for (final c in mine)
                if (!inside.contains(c.id) &&
                    ChallengePermissions.canEnroll(params, c, _now()))
                  c,
            ],
          ),
        );
    }
  }
}
