import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/session.dart';
import '../repositories/goals_repository.dart';

/// «Deshacer · 72h»: la sesión vuelve a su estado anterior.
class UndoSessionDone extends UseCase<PlannedSession, String> {
  const UndoSessionDone(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<PlannedSession>> call(String params) =>
      _repository.undoSessionDone(params);
}
