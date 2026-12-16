import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/event.dart';
import '../repositories/events_repository.dart';

class ClubEventsQuery {
  const ClubEventsQuery(this.clubId, {this.attended = false});
  final String clubId;

  /// Los pasados a los que fui (beneficio del club, CLUB-034).
  final bool attended;
}

/// Eventos de un club (CLUB-023): los mismos eventos de «12 · Eventos».
class GetClubEvents extends UseCase<List<Event>, ClubEventsQuery> {
  const GetClubEvents(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<List<Event>>> call(ClubEventsQuery params) =>
      _repository.getClubEvents(params.clubId, attended: params.attended);
}
