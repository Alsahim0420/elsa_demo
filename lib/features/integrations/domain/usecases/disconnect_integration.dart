import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/integration_connection.dart';
import '../entities/integration_provider.dart';
import '../repositories/integrations_repository.dart';

class DisconnectIntegration
    extends UseCase<IntegrationConnection, IntegrationProvider> {
  const DisconnectIntegration(this._repository);
  final IntegrationsRepository _repository;

  @override
  Future<Result<IntegrationConnection>> call(IntegrationProvider provider) =>
      _repository.disconnect(provider);
}
