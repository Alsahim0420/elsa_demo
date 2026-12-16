import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/event.dart';
import '../entities/event_failure.dart';
import '../repositories/events_repository.dart';
import '../services/event_permissions.dart';

class CancelEventParams {
  const CancelEventParams(this.event, this.reason);
  final Event event;

  /// «Por lluvia fuerte en la vía» (EVT-010 · cancelado).
  final String reason;
}

/// Cancelar el evento, ya confirmado (propuesto). Avisa a los inscritos y
/// anula sus entradas en el servidor.
class CancelEvent extends UseCase<void, CancelEventParams> {
  CancelEvent(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final EventsRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<void>> call(CancelEventParams params) async {
    final e = params.event;
    if (e.cancelled) return const Ok(null);
    if (!EventPermissions.can(e, EventAction.cancel, now: _now())) {
      return const Err(EventFailure(EventFailureType.forbidden));
    }
    return _repository.cancel(e.id, params.reason.trim());
  }
}
