import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/event.dart';
import '../entities/event_failure.dart';
import '../repositories/events_repository.dart';
import '../services/event_rules.dart';

/// «Salir del Evento» o salir de la lista de espera, ya confirmado
/// (EVT-011 · «¿Cancelar inscripción?»). Solo hasta que empieza.
class LeaveEvent extends UseCase<void, Event> {
  LeaveEvent(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final EventsRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<void>> call(Event params) async {
    if (!params.my.isIn) return const Ok(null);
    if (!EventRules.canCancelRegistration(params, _now())) {
      return const Err(EventFailure(EventFailureType.closed));
    }
    return _repository.leave(params.id);
  }
}
