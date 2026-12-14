import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../integrations/domain/entities/synced_activity.dart';
import '../entities/challenge_activity.dart';
import '../repositories/challenges_repository.dart';

/// Una actividad sincronizada suma a mis retos.
class RecordSyncedActivity extends UseCase<void, SyncedActivity> {
  const RecordSyncedActivity(this._repository);
  final ChallengesRepository _repository;

  @override
  Future<Result<void>> call(SyncedActivity params) =>
      _repository.record(ChallengeActivity.ofSynced(params));
}

/// Una sesión del plan cambió: hecha, suma; deshecha, deja de contar.
class RecordSessionChange extends UseCase<void, PlannedSession> {
  const RecordSessionChange(this._repository);
  final ChallengesRepository _repository;

  @override
  Future<Result<void>> call(PlannedSession params) =>
      params.status == SessionStatus.done
      ? _repository.record(ChallengeActivity.ofSession(params))
      : _repository.forget(ChallengeActivity.sessionKey(params.id));
}
