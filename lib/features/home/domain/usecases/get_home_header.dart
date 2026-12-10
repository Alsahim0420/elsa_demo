import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/subscription.dart';
import '../../../goals/domain/usecases/get_subscription_tier.dart';
import '../entities/home_header.dart';
import '../repositories/home_repository.dart';

/// Barra superior: el plan (Free o Premium, de objetivos) con su periodo y
/// las notificaciones sin leer.
class GetHomeHeader extends UseCase<HomeHeader, NoParams> {
  const GetHomeHeader(this._repository, this._getSubscriptionTier);

  final HomeRepository _repository;
  final GetSubscriptionTier _getSubscriptionTier;

  @override
  Future<Result<HomeHeader>> call(NoParams params) async {
    final results = await (
      _getSubscriptionTier(params),
      _repository.getAccount(),
    ).wait;
    final (tier, account) = results;
    return switch ((tier, account)) {
      (Err(:final failure), _) => Err(failure),
      (_, Err(:final failure)) => Err(failure),
      (Ok(value: final t), Ok(value: final a)) => Ok(
        HomeHeader(
          plan: t == SubscriptionTier.free
              ? const PlanBadge(PlanBadgeKind.free)
              : PlanBadge(switch (a.premiumPeriod) {
                  PremiumPeriod.trial => PlanBadgeKind.trial,
                  PremiumPeriod.active => PlanBadgeKind.premium,
                  PremiumPeriod.renewing => PlanBadgeKind.renewing,
                }, daysLeft: a.premiumDaysLeft),
          unreadNotifications: a.unreadNotifications,
        ),
      ),
    };
  }
}
