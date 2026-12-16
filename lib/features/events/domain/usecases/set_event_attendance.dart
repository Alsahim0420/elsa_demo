import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/event.dart';
import '../entities/event_failure.dart';
import '../repositories/events_repository.dart';

class SetEventAttendanceParams {
  const SetEventAttendanceParams(this.event, this.value);
  final Event event;
  final EventAttendance value;
}

/// «Sí, voy | No puedo» (EVT-010) y «Voy | No voy» del club (CLUB-024).
/// Responder «Voy» sin estar inscrita es inscribirse.
class SetEventAttendance extends UseCase<void, SetEventAttendanceParams> {
  SetEventAttendance(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final EventsRepository _repository;
  final DateTime Function() _now;

  @override
  Future<Result<void>> call(SetEventAttendanceParams params) async {
    final e = params.event;
    if (e.my.attendance == params.value) return const Ok(null);
    if (e.cancelled || !_now().isBefore(e.startsAt)) {
      return const Err(EventFailure(EventFailureType.closed));
    }
    if (!e.my.isRegistered) {
      return params.value == EventAttendance.going
          ? _repository.join(e.id)
          : const Ok(null);
    }
    return _repository.setAttendance(e.id, params.value);
  }
}
