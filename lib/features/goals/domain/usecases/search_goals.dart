import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

/// Busca objetivos del catálogo por nombre.
class SearchGoals extends UseCase<List<Goal>, String> {
  const SearchGoals(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<List<Goal>>> call(String params) =>
      _repository.searchGoals(params.trim());
}
