import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/session.dart';
import '../repositories/goals_repository.dart';

/// Omite una sesión planeada (propuesto: no está en Penpot).
class SkipSession extends UseCase<PlannedSession, String> {
  const SkipSession(this._repository);
  final GoalsRepository _repository;

  @override
  Future<Result<PlannedSession>> call(String params) =>
      _repository.skipSession(params);
}
