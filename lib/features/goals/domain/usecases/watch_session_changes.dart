import '../entities/session.dart';
import '../repositories/goals_repository.dart';

/// Flujo de sesiones que cambian (hecha, deshecha, omitida o movida).
class WatchSessionChanges {
  const WatchSessionChanges(this._repository);
  final GoalsRepository _repository;

  Stream<PlannedSession> call() => _repository.sessionChanges;
}
