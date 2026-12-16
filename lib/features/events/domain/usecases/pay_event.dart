import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/profile.dart';
import '../entities/event.dart';
import '../entities/event_failure.dart';
import '../entities/event_payment.dart';
import '../repositories/events_repository.dart';
import '../services/event_permissions.dart';
import 'join_event.dart';

/// «Pagar evento» (EVT-008): el cobro lo hace la pasarela; al volver se
/// consulta cómo quedó.
class PayEvent extends UseCase<PaymentCheck, Event> {
  PayEvent(this._repository, this._profile, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final EventsRepository _repository;
  final Profile? Function() _profile;
  final DateTime Function() _now;

  @override
  Future<Result<PaymentCheck>> call(Event params) async {
    if (EventPermissions.joinBlock(params, _now()) case final block?) {
      return block == JoinBlock.alreadyIn
          ? const Ok(PaymentCheck.approved)
          : const Err(EventFailure(EventFailureType.closed));
    }
    if (params.isOfficial && JoinEvent.missingData(_profile())) {
      return const Err(EventFailure(EventFailureType.missingData));
    }
    return _repository.pay(params.id);
  }
}
