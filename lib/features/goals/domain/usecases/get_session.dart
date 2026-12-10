import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/session.dart';
import '../repositories/goals_repository.dart';

/// Detalle de una sesión.
class GetSession extends UseCase<PlannedSession, String> {
  const GetSession(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<PlannedSession>> call(String params) =>
      _repository.getSession(params);
}
