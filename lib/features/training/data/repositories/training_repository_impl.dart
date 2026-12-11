import '../../../../core/error/result.dart';
import '../../domain/entities/performance.dart';
import '../../domain/entities/recovery.dart';
import '../../domain/entities/training_failure.dart';
import '../../../profile/domain/entities/training_zones.dart';
import '../../domain/entities/zones.dart';
import '../../domain/repositories/training_repository.dart';
import '../datasources/training_exception.dart';
import '../datasources/training_remote_data_source.dart';
import '../models/recovery_model.dart';

/// Con [heartRateZones], los límites de «Zonas de esfuerzo» salen de las
/// zonas de FC del perfil (fuente única).
class TrainingRepositoryImpl implements TrainingRepository {
  TrainingRepositoryImpl({required this._remote, this._heartRateZones});

  final TrainingRemoteDataSource _remote;
  final List<ZoneRange>? Function()? _heartRateZones;

  Future<Result<T>> _run<T>(
    Future<T> Function() action, {
    TrainingFailureType onError = TrainingFailureType.loadFailed,
  }) async {
    try {
      return Ok(await action());
    } on TrainingException {
      return Err(TrainingFailure(onError));
    } catch (_) {
      return const Err(TrainingFailure(TrainingFailureType.unknown));
    }
  }

  @override
  Future<Result<PerformanceSnapshot>> getPerformance(DateTime day) =>
      _run(() async => (await _remote.fetchPerformance(day)).toEntity());

  @override
  Future<Result<List<PerformancePoint>>> getPerformanceSeries(
    DateTime from,
    DateTime to,
  ) => _run(
    () async => [
      for (final p in await _remote.fetchPerformanceSeries(from, to))
        p.toEntity(),
    ],
  );

  @override
  Future<Result<String>> getCoachMessage() => _run(_remote.fetchCoachMessage);

  @override
  Future<Result<RecoveryStatus>> getRecovery() =>
      _run(() async => (await _remote.fetchRecovery()).toEntity());

  @override
  Future<Result<RecoveryStatus>> saveRecovery(RecoveryEntry entry) => _run(
    () async =>
        (await _remote.saveRecovery(RecoveryEntryModel.fromEntity(entry)))
            .toEntity(),
    onError: TrainingFailureType.saveFailed,
  );

  @override
  Future<Result<WeekZones>> getWeekZones(DateTime weekStart) => _run(() async {
    final zones = (await _remote.fetchWeekZones(weekStart)).toEntity();
    final bounds = _heartRateZones?.call();
    return bounds == null ? zones : zones.withBounds(bounds);
  });
}
