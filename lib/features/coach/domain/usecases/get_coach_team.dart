import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/coach_agent.dart';
import '../repositories/coach_repository.dart';

/// «Tu equipo» (COA-003): Coach, Nutricionista y Bienestar.
class GetCoachTeam extends UseCase<List<CoachAgent>, NoParams> {
  const GetCoachTeam(this._repository);
  final CoachRepository _repository;

  @override
  Future<Result<List<CoachAgent>>> call(NoParams params) =>
      _repository.getTeam();
}
