part of 'training_week_bloc.dart';

/// De dónde salen las zonas de esfuerzo.
enum ZonesSource { heartRate, power }

final class TrainingWeekState {
  const TrainingWeekState({
    this.status = TrainingStatus.loading,
    this.weekStart,
    this.thisWeek,
    this.analysis,
    this.metric = VolumeMetric.duration,
    this.zonesSource = ZonesSource.heartRate,
    this.range = TrendRange.days15,
    this.trendStatus = TrainingStatus.loading,
    this.trend = const [],
  });

  final TrainingStatus status;

  /// Lunes de la semana que se ve y de la actual.
  final DateTime? weekStart;
  final DateTime? thisWeek;
  final WeekAnalysis? analysis;
  final VolumeMetric metric;
  final ZonesSource zonesSource;
  final TrendRange range;
  final TrainingStatus trendStatus;
  final List<PerformancePoint> trend;

  /// Semanas desde la actual (negativo: pasadas).
  int get weekOffset {
    final w = weekStart, t = thisWeek;
    if (w == null || t == null) return 0;
    return (DateTime.utc(
              w.year,
              w.month,
              w.day,
            ).difference(DateTime.utc(t.year, t.month, t.day)).inDays /
            7)
        .round();
  }

  bool get canGoBack => weekOffset > -TrainingWeekBloc.weeksBack;

  TrainingWeekState copyWith({
    TrainingStatus? status,
    DateTime? Function()? weekStart,
    DateTime? Function()? thisWeek,
    WeekAnalysis? Function()? analysis,
    VolumeMetric? metric,
    ZonesSource? zonesSource,
    TrendRange? range,
    TrainingStatus? trendStatus,
    List<PerformancePoint>? trend,
  }) => TrainingWeekState(
    status: status ?? this.status,
    weekStart: weekStart != null ? weekStart() : this.weekStart,
    thisWeek: thisWeek != null ? thisWeek() : this.thisWeek,
    analysis: analysis != null ? analysis() : this.analysis,
    metric: metric ?? this.metric,
    zonesSource: zonesSource ?? this.zonesSource,
    range: range ?? this.range,
    trendStatus: trendStatus ?? this.trendStatus,
    trend: trend ?? this.trend,
  );
}
