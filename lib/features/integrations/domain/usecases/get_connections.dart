import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/integration_connection.dart';
import '../repositories/integrations_repository.dart';

class GetConnections extends UseCase<List<IntegrationConnection>, NoParams> {
  const GetConnections(this._repository);
  final IntegrationsRepository _repository;

  @override
  Future<Result<List<IntegrationConnection>>> call(NoParams params) =>
      _repository.getConnections();
}
