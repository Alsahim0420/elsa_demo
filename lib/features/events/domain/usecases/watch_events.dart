import '../entities/event_change.dart';
import '../repositories/events_repository.dart';

/// Cambios de eventos para mantener al día todas las pantallas.
class WatchEvents {
  const WatchEvents(this._repository);
  final EventsRepository _repository;

  Stream<EventChange> call() => _repository.changes;
}
