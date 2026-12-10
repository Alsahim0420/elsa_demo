import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/subscription.dart';
import '../repositories/goals_repository.dart';

/// Plan de suscripción de la persona.
class GetSubscriptionTier extends UseCase<SubscriptionTier, NoParams> {
  const GetSubscriptionTier(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<SubscriptionTier>> call(NoParams params) =>
      _repository.getSubscriptionTier();
}
