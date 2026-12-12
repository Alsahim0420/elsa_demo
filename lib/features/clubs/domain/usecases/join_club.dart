import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/subscription.dart';
import '../../../goals/domain/usecases/get_subscription_tier.dart';
import '../entities/club.dart';
import '../entities/club_failure.dart';
import '../repositories/clubs_repository.dart';
import '../services/club_limits.dart';

/// Entra a un club público o pide entrada a uno privado. Con el plan Free
/// hay un máximo de clubes ([ClubLimits.freeClubs]); si no se pudo saber el
/// plan, decide el servidor.
class JoinClub extends UseCase<void, Club> {
  const JoinClub(this._repository, this._getTier);
  final ClubsRepository _repository;
  final GetSubscriptionTier _getTier;

  @override
  Future<Result<void>> call(Club params) async {
    if (params.isMember || params.standing == ClubStanding.requested) {
      return const Ok(null);
    }
    if (await _getTier(const NoParams()) case Ok(
      value: SubscriptionTier.free,
    )) {
      if (await _repository.countMemberships() case Ok(:final value)
          when value >= ClubLimits.freeClubs) {
        return const Err(ClubFailure(ClubFailureType.planLimit));
      }
    }
    return _repository.join(params.id);
  }
}
