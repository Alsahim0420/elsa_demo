import '../entities/synced_activity.dart';
import '../repositories/integrations_repository.dart';

/// Actividades nuevas, de cualquier proveedor y pantalla (los retos las
/// suman).
class WatchNewActivities {
  const WatchNewActivities(this._repository);
  final IntegrationsRepository _repository;

  Stream<SyncedActivity> call() => _repository.newActivities;
}
