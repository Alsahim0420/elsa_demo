import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/event_query.dart';
import '../repositories/events_repository.dart';

class EventsQuery {
  const EventsQuery(this.filter, {this.cursor});
  final EventFilter filter;
  final String? cursor;
}

/// Descubrir, Mis eventos y Pasados (EVT-002).
class GetEvents extends UseCase<EventPage, EventsQuery> {
  const GetEvents(this._repository);
  final EventsRepository _repository;

  @override
  Future<Result<EventPage>> call(EventsQuery params) =>
      _repository.getEvents(params.filter, cursor: params.cursor);
}
