import '../models/performance_model.dart';
import '../models/recovery_model.dart';
import '../models/week_zones_model.dart';

/// API de Entreno (métricas de rendimiento, recuperación y zonas).
abstract interface class TrainingRemoteDataSource {
  Future<PerformanceModel> fetchPerformance(DateTime day);

  /// Un punto por día de [from] a [to], ambos incluidos.
  Future<List<PerformancePointModel>> fetchPerformanceSeries(
    DateTime from,
    DateTime to,
  );

  Future<String> fetchCoachMessage();

  Future<RecoveryStatusModel> fetchRecovery();

  Future<RecoveryStatusModel> saveRecovery(RecoveryEntryModel entry);

  Future<WeekZonesModel> fetchWeekZones(DateTime weekStart);
}
