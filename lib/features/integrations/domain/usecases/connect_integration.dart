import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/integration_connection.dart';
import '../entities/integration_provider.dart';
import '../repositories/integrations_repository.dart';

/// Conecta (o reconecta) un proveedor.
class ConnectIntegration
    extends UseCase<IntegrationConnection, IntegrationProvider> {
  const ConnectIntegration(this._repository);
  final IntegrationsRepository _repository;

  @override
  Future<Result<IntegrationConnection>> call(IntegrationProvider provider) =>
      _repository.connect(provider);
}
