import '../../../../core/l10n/app_strings.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../goals/presentation/widgets/goals_texts.dart';
import '../../domain/entities/load_week.dart';
import '../../domain/entities/performance.dart';
import '../../domain/entities/recovery.dart';
import '../../domain/entities/week_volume.dart';
import '../../domain/validators/recovery_validators.dart';

/// Textos de Entreno que dependen de datos del dominio.
extension TrainingTexts on AppStrings {
  List<String> get readinessLabels => [
    readinessRecovering,
    readinessOptimal,
    readinessProductive,
    readinessStrained,
  ];

  String readinessOf(Readiness r) => readinessLabels[r.index];

  String acwrBandOf(AcwrBand b) => switch (b) {
    AcwrBand.low => acwrLow,
    AcwrBand.optimal => acwrOptimal,
    AcwrBand.high => acwrHigh,
    AcwrBand.veryHigh => acwrVeryHigh,
  };

  String recoveryMetricName(RecoveryMetricKind k) => switch (k) {
    RecoveryMetricKind.hrv => recoveryHrv,
    RecoveryMetricKind.restingHr => recoveryRestingHr,
    RecoveryMetricKind.sleep => recoverySleep,
  };

  /// «HRV · Garmin Health».
  String recoveryLabelOf(RecoveryMetric m) =>
      recoverySource(recoveryMetricName(m.kind), m.source ?? recoveryManual);

  /// «62 ms · 55 a 75 ms», «58 ppm · Sobre 45 a 55 ppm», «7 h 20 min · 7 a
  /// 9 h».
  String recoveryValueOf(RecoveryMetric m) {
    String unit(double v) => switch (m.kind) {
      RecoveryMetricKind.hrv => '${v.round()} $unitMs',
      RecoveryMetricKind.restingHr => '${v.round()} $unitPpm',
      RecoveryMetricKind.sleep => sleepDuration(v),
    };
    final range = switch (m.kind) {
      RecoveryMetricKind.sleep => '${m.min.round()} a ${m.max.round()} h',
      RecoveryMetricKind.hrv => '${m.min.round()} a ${m.max.round()} $unitMs',
      RecoveryMetricKind.restingHr =>
        '${m.min.round()} a ${m.max.round()} $unitPpm',
    };
    final where = switch (m.position) {
      RangePosition.within => range,
      RangePosition.above => rangeAbove(range),
      RangePosition.below => rangeBelow(range),
    };
    return '${unit(m.value)} · $where';
  }

  String? recoveryError(RecoveryError? e) => switch (e) {
    null => null,
    RecoveryError.required => validationRequired,
    RecoveryError.sleepRange => validationSleepRange,
    RecoveryError.restingHrRange => validationRestingHrRange,
    RecoveryError.hrvRange => validationHrvRange,
  };

  String sessionNameOf(PlannedSession s) => s.name ?? sessionTitleOf(s);

  /// Valor de una semana del calendario: planificado (futura), hecho sobre
  /// planificado (actual) o hecho con su carga (pasada).
  String loadWeekValue(LoadWeek w, {required bool current}) {
    if (w.planned) return loadPlanned(w.minutes);
    if (current) {
      final planned = w.sessions.fold(0, (sum, s) => sum + s.minutes);
      return loadProgress(w.minutes, planned);
    }
    return loadDone(w.minutes, w.tss);
  }

  String volumeValue(VolumeMetric metric, double value) => switch (metric) {
    VolumeMetric.duration => durationShort(value.round()),
    VolumeMetric.distance => km(value),
    VolumeMetric.load => loadTss(value.round()),
  };

  Map<VolumeMetric, String> get volumeMetricOptions => {
    VolumeMetric.duration: metricDuration,
    VolumeMetric.distance: metricDistance,
    VolumeMetric.load: metricLoad,
  };

  Map<TrendRange, String> get trendRangeOptions => {
    for (final r in TrendRange.values) r: trendRange(r.days),
  };
}
