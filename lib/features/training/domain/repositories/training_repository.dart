import '../../../../core/error/result.dart';
import '../entities/performance.dart';
import '../entities/recovery.dart';
import '../entities/zones.dart';

/// Datos propios de Entreno. Las sesiones y el plan salen de objetivos.
abstract interface class TrainingRepository {
  /// Rendimiento de [day] (el de hoy o el del cierre de una semana).
  Future<Result<PerformanceSnapshot>> getPerformance(DateTime day);

  /// Serie diaria de [from] a [to], ambos incluidos.
  Future<Result<List<PerformancePoint>>> getPerformanceSeries(
    DateTime from,
    DateTime to,
  );

  /// «Tu coach dice» de hoy.
  Future<Result<String>> getCoachMessage();

  Future<Result<RecoveryStatus>> getRecovery();

  /// Guarda las métricas ingresadas a mano.
  Future<Result<RecoveryStatus>> saveRecovery(RecoveryEntry entry);

  /// Zonas de la semana que empieza en [weekStart].
  Future<Result<WeekZones>> getWeekZones(DateTime weekStart);
}
