import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/events_repository.dart';

class InviteToEventParams {
  const InviteToEventParams(this.eventId, this.personIds);
  final String eventId;
  final List<String> personIds;
}

/// «Invitar seguidores» (EVT-005 · paso 3).
class InviteToEvent extends UseCase<void, InviteToEventParams> {
  const InviteToEvent(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<void>> call(InviteToEventParams params) =>
      params.personIds.isEmpty
      ? Future.value(const Ok(null))
      : _repository.invite(params.eventId, params.personIds);
}
