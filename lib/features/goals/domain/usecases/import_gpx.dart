import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/race_route.dart';
import '../repositories/goals_repository.dart';

/// «Agregar la ruta (GPX)»: elige un archivo y lo lee.
class ImportGpx extends UseCase<GpxImport, NoParams> {
  const ImportGpx(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<GpxImport>> call(NoParams params) => _repository.importGpx();
}
