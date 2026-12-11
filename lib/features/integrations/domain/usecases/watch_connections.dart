import '../entities/integration_connection.dart';
import '../repositories/integrations_repository.dart';

/// Flujo con las conexiones cada vez que una cambia.
class WatchConnections {
  const WatchConnections(this._repository);
  final IntegrationsRepository _repository;

  Stream<List<IntegrationConnection>> call() => _repository.connectionChanges;
}
