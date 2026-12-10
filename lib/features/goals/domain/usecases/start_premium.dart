import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/subscription.dart';
import '../repositories/goals_repository.dart';

/// «Quiero ser Premium» (simulado: se activa al instante).
class StartPremium extends UseCase<SubscriptionTier, NoParams> {
  const StartPremium(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<SubscriptionTier>> call(NoParams params) =>
      _repository.startPremium();
}
