import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/domain/usecases/billing_usecases.dart';
import '../entities/club.dart';
import '../entities/club_failure.dart';
import '../repositories/clubs_repository.dart';

/// Entra a un club público o pide entrada a uno privado. En Freemium hay
/// un máximo de clubes, contando las solicitudes (lo dicen los derechos,
/// [ProFeature.clubs]); el servidor aplica la misma regla.
class JoinClub extends UseCase<void, Club> {
  const JoinClub(this._repository, this._has);
  final ClubsRepository _repository;
  final HasEntitlement _has;

  @override
  Future<Result<void>> call(Club params) async {
    if (params.isMember || params.standing == ClubStanding.requested) {
      return const Ok(null);
    }
    if (_has.limit(ProFeature.clubs) != null) {
      if (await _repository.countMemberships() case Ok(:final value)
          when !_has(ProFeature.clubs, used: value)) {
        return const Err(ClubFailure(ClubFailureType.planLimit));
      }
    }
    return _repository.join(params.id);
  }
}
