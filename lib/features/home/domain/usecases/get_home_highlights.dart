import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/home_highlights.dart';
import '../repositories/home_repository.dart';

/// Próximo evento con la comunidad y mensaje del coach.
class GetHomeHighlights extends UseCase<HomeHighlights, NoParams> {
  const GetHomeHighlights(this._repository);
  final HomeRepository _repository;

  @override
  Future<Result<HomeHighlights>> call(NoParams params) =>
      _repository.getHighlights();
}
