part of 'training_week_bloc.dart';

sealed class TrainingWeekEvent {
  const TrainingWeekEvent();
}

/// Abre Entreno · Semana.
final class TrainingWeekStarted extends TrainingWeekEvent {
  const TrainingWeekStarted();
}

/// «Reintentar».
final class TrainingWeekRetried extends TrainingWeekEvent {
  const TrainingWeekRetried();
}

/// ‹ o › del selector de semana (−1 o +1).
final class TrainingWeekShifted extends TrainingWeekEvent {
  const TrainingWeekShifted(this.weeks);
  final int weeks;
}

/// «Esta semana».
final class TrainingCurrentWeekRequested extends TrainingWeekEvent {
  const TrainingCurrentWeekRequested();
}

/// Duración · Distancia · Carga.
final class TrainingVolumeMetricChanged extends TrainingWeekEvent {
  const TrainingVolumeMetricChanged(this.metric);
  final VolumeMetric metric;
}

/// Frecuencia cardíaca · Potencia.
final class TrainingZonesSourceChanged extends TrainingWeekEvent {
  const TrainingZonesSourceChanged(this.source);
  final ZonesSource source;
}

/// 15d · 30d · 90d.
final class TrainingTrendRangeChanged extends TrainingWeekEvent {
  const TrainingTrendRangeChanged(this.range);
  final TrendRange range;
}

/// Cambió una sesión del plan (lo lanza el propio bloc).
final class _WeekSessionsChanged extends TrainingWeekEvent {
  const _WeekSessionsChanged(this.session);
  final PlannedSession session;
}
