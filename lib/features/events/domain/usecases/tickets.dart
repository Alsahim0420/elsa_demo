import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/event_door.dart';
import '../entities/event_ticket.dart';
import '../repositories/events_repository.dart';

/// «Mis QRs» (EVT-024).
class GetTickets extends UseCase<TicketBook, NoParams> {
  const GetTickets(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<TicketBook>> call(NoParams params) => _repository.getTickets();
}

/// Lista de la puerta (EVT-026).
class GetDoor extends UseCase<DoorList, String> {
  const GetDoor(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<DoorList>> call(String params) => _repository.getDoor(params);
}

class CheckInParams {
  const CheckInParams(this.eventId, this.code);
  final String eventId;

  /// Lo que trae el QR, o el id de la entrada al marcar a mano.
  final String code;
}

/// Validar una entrada (EVT-026).
class CheckIn extends UseCase<CheckInResult, CheckInParams> {
  const CheckIn(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<CheckInResult>> call(CheckInParams params) =>
      _repository.checkIn(params.eventId, params.code.trim());
}
