import '../../../../core/domain/cursor_page.dart';
import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/events_repository.dart';

class ParticipantsQuery {
  const ParticipantsQuery(this.eventId, {this.cursor});
  final String eventId;
  final String? cursor;
}

/// Pestaña «Participantes» del detalle (propuesta).
class GetParticipants
    extends UseCase<CursorPage<PersonRef>, ParticipantsQuery> {
  const GetParticipants(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<CursorPage<PersonRef>>> call(ParticipantsQuery params) =>
      _repository.getParticipants(params.eventId, cursor: params.cursor);
}
