import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/domain/usecases/billing_usecases.dart';
import '../entities/event_viewer.dart';
import '../repositories/events_repository.dart';

/// Quién mira: staff de ELSA y si tiene Pro (precio con descuento Pro).
class GetEventViewer extends UseCase<EventViewer, NoParams> {
  const GetEventViewer(this._repository, this._has);
  final EventsRepository _repository;
  final HasEntitlement _has;

  @override
  Future<Result<EventViewer>> call(NoParams params) async {
    final premium = _has(ProFeature.proPricing);
    return switch (await _repository.getViewer()) {
      Ok(:final value) => Ok(
        EventViewer(elsaStaff: value.elsaStaff, premium: premium),
      ),
      Err() => Ok(EventViewer(premium: premium)),
    };
  }
}
