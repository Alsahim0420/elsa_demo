import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/session.dart';
import '../repositories/goals_repository.dart';

/// «Marcar como hecha».
class MarkSessionDone extends UseCase<PlannedSession, String> {
  const MarkSessionDone(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<PlannedSession>> call(String params) =>
      _repository.markSessionDone(params);
}
