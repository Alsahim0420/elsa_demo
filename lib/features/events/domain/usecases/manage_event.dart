import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/event_failure.dart';
import '../entities/event_payment.dart';
import '../repositories/events_repository.dart';
import '../validators/event_validators.dart';

/// Pagos del evento (EVT-014).
class GetEventPayments extends UseCase<EventPayments, String> {
  const GetEventPayments(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<EventPayments>> call(String params) =>
      _repository.getPayments(params);
}

class RegisterAttendeeParams {
  const RegisterAttendeeParams(this.eventId, this.draft);
  final String eventId;
  final AttendeeDraft draft;
}

/// «Inscribir asistente» (EVT-015): queda registrado quién lo inscribió.
class RegisterAttendee extends UseCase<void, RegisterAttendeeParams> {
  const RegisterAttendee(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<void>> call(RegisterAttendeeParams params) async {
    final c = params.draft.contact.trim();
    if (c.isEmpty || (c.contains('@') && !EventValidators.isEmail(c))) {
      return const Err(EventFailure(EventFailureType.invalid));
    }
    return _repository.registerAttendee(params.eventId, params.draft);
  }
}

class RemoveAttendeeParams {
  const RemoveAttendeeParams(this.eventId, this.personId);
  final String eventId;
  final String personId;
}

/// Quitar a un inscrito, ya confirmado (propuesto). Si hay lista de espera,
/// entra la siguiente.
class RemoveAttendee extends UseCase<void, RemoveAttendeeParams> {
  const RemoveAttendee(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<void>> call(RemoveAttendeeParams params) =>
      _repository.removeAttendee(params.eventId, params.personId);
}

/// Recordatorios enviados (EVT-016).
class GetReminderStats extends UseCase<ReminderStats, String> {
  const GetReminderStats(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<ReminderStats>> call(String params) =>
      _repository.getReminderStats(params);
}
