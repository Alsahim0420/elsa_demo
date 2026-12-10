import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/race_route.dart';
import '../repositories/goals_repository.dart';

/// «Buscar ruta»: rutas propuestas para la carrera.
class SearchRaceRoutes extends UseCase<List<RaceRoute>, String> {
  const SearchRaceRoutes(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<List<RaceRoute>>> call(String params) =>
      _repository.searchRaceRoutes(params.trim());
}
