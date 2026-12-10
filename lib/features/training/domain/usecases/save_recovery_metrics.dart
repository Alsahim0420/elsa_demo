import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/recovery.dart';
import '../repositories/training_repository.dart';

/// Guarda sueño, FC en reposo y HRV ingresados a mano.
class SaveRecoveryMetrics extends UseCase<RecoveryStatus, RecoveryEntry> {
  const SaveRecoveryMetrics(this._repository);
  final TrainingRepository _repository;

  @override
  Future<Result<RecoveryStatus>> call(RecoveryEntry entry) =>
      _repository.saveRecovery(entry);
}
