import '../../../goals/domain/entities/session.dart';
import 'performance.dart';
import 'recovery.dart';
import 'week_volume.dart';
import 'zones.dart';

/// Vista Hoy: carrusel (rendimiento, coach, recuperación) y plan de hoy.
class TodayOverview {
  const TodayOverview({
    required this.hasPlan,
    required this.performance,
    required this.previousPerformance,
    required this.coachMessage,
    required this.recovery,
    this.todaySession,
  });

  /// La persona tiene un plan (está unida a un objetivo).
  final bool hasPlan;
  final PerformanceSnapshot performance;

  /// El de ayer, para las flechas («cambio contra el día anterior»).
  final PerformanceSnapshot previousPerformance;
  final String coachMessage;
  final RecoveryStatus recovery;

  /// `null`: día de descanso.
  final PlannedSession? todaySession;
}

/// Vista Semana de una semana: volumen, balance de cargas y zonas.
class WeekAnalysis {
  const WeekAnalysis({
    required this.hasPlan,
    required this.volume,
    this.balance,
    this.balanceSeries = const [],
    this.zones,
  });

  final bool hasPlan;
  final WeekVolume volume;

  /// `null` en semanas futuras («Aún no hay datos de esta semana.»).
  final PerformanceSnapshot? balance;

  /// Fitness y fatiga día a día, del lunes a hoy (o al domingo).
  final List<PerformancePoint> balanceSeries;
  final WeekZones? zones;
}
