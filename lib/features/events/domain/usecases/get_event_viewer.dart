import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/subscription.dart';
import '../../../goals/domain/usecases/get_subscription_tier.dart';
import '../entities/event_viewer.dart';
import '../repositories/events_repository.dart';

/// Quién mira: staff de ELSA y si es Premium (precio con descuento Pro).
class GetEventViewer extends UseCase<EventViewer, NoParams> {
  const GetEventViewer(this._repository, this._getTier);
  final EventsRepository _repository;
  final GetSubscriptionTier _getTier;

  @override
  Future<Result<EventViewer>> call(NoParams params) async {
    final premium = switch (await _getTier(const NoParams())) {
      Ok(:final value) => value == SubscriptionTier.premium,
      Err() => false,
    };
    return switch (await _repository.getViewer()) {
      Ok(:final value) => Ok(
        EventViewer(elsaStaff: value.elsaStaff, premium: premium),
      ),
      Err() => Ok(EventViewer(premium: premium)),
    };
  }
}
