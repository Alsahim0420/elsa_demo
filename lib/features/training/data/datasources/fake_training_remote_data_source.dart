import 'dart:math' as math;

import '../../domain/entities/performance.dart';
import '../../domain/entities/recovery.dart';
import '../models/performance_model.dart';
import '../models/recovery_model.dart';
import '../models/week_zones_model.dart';
import 'training_exception.dart';
import 'training_remote_data_source.dart';

/// Servidor simulado de Entreno, con los datos de Penpot (ENT-006…010):
///
/// - Hoy: Fitness 56, Fatiga 57, Forma -1, ACWR 0,59, ramp-up +0 TSS/sem,
///   estado «Óptimo». Los demás días salen de una curva suave alrededor.
/// - «Tu coach dice»: [coachMessage].
/// - Recuperación: con [hasDevice], HRV 62 ms (55 a 75), FC en reposo
///   58 ppm (45 a 55, por encima) y sueño 7 h 20 min (7 a 9), de «Garmin
///   Health». Sin dispositivo no hay datos hasta que se guardan a mano.
/// - Zonas de FC con FC máx 192 ppm: 20 · 45 · 15 · 10 · 7 · 3 %.
/// - [failPerformance], [failRecovery], [failSave] y [failZones] hacen
///   fallar cada parte.
class FakeTrainingRemoteDataSource implements TrainingRemoteDataSource {
  FakeTrainingRemoteDataSource({
    this.latency = const Duration(milliseconds: 500),
    this.hasDevice = true,
    this.coachMessage =
        'Ayer cerraste con buena carga. Hoy toca un rodaje suave en zona 2 '
        'para recuperar.',
    this.failPerformance = false,
    this.failRecovery = false,
    this.failSave = false,
    this.failZones = false,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration latency;
  bool hasDevice;
  String coachMessage;
  bool failPerformance;
  bool failRecovery;
  bool failSave;
  bool failZones;
  final DateTime Function() _now;

  /// Métricas guardadas a mano (sin dispositivo).
  List<RecoveryMetricModel> _manual = const [];

  static const maxHr = 192;

  Future<void> _load(bool fail) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (fail) throw const TrainingException(TrainingException.network);
  }

  /// Días antes de hoy (0 hoy, negativo en el futuro).
  int _daysAgo(DateTime day) {
    final n = _now();
    return DateTime.utc(
      n.year,
      n.month,
      n.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
  }

  PerformancePointModel _point(DateTime day) {
    final d = _daysAgo(day).toDouble();
    final fitness = 56 - d * 0.15 + 2 * math.sin(d / 5);
    final fatigue = 57 - d * 0.1 + 6 * math.sin(d / 3);
    return PerformancePointModel(
      date: DateTime(day.year, day.month, day.day),
      fitness: fitness,
      fatigue: fatigue,
      form: fitness - fatigue,
      acwr: 0.59 + 0.15 * math.sin(d / 4),
    );
  }

  static Readiness readinessOf(int form) => form > 5
      ? Readiness.recovering
      : form >= -10
      ? Readiness.optimal
      : form >= -25
      ? Readiness.productive
      : Readiness.strained;

  @override
  Future<PerformanceModel> fetchPerformance(DateTime day) async {
    await _load(failPerformance);
    final p = _point(day);
    final week = _point(day.subtract(const Duration(days: 7)));
    final form = p.fitness.round() - p.fatigue.round();
    return PerformanceModel(
      readiness: readinessOf(form),
      fitness: p.fitness.round(),
      fatigue: p.fatigue.round(),
      form: form,
      acwr: double.parse(p.acwr.toStringAsFixed(2)),
      rampUp: _daysAgo(day) == 0 ? 0 : ((p.fitness - week.fitness) * 7).round(),
    );
  }

  @override
  Future<List<PerformancePointModel>> fetchPerformanceSeries(
    DateTime from,
    DateTime to,
  ) async {
    await _load(failPerformance);
    final days = DateTime.utc(
      to.year,
      to.month,
      to.day,
    ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
    return [
      for (var i = 0; i <= days; i++)
        _point(DateTime(from.year, from.month, from.day + i)),
    ];
  }

  @override
  Future<String> fetchCoachMessage() async {
    await _load(failPerformance);
    return coachMessage;
  }

  static const _garmin = 'Garmin Health';

  @override
  Future<RecoveryStatusModel> fetchRecovery() async {
    await _load(failRecovery);
    return RecoveryStatusModel(
      hasDevice: hasDevice,
      metrics: hasDevice
          ? const [
              RecoveryMetricModel(
                kind: RecoveryMetricKind.hrv,
                value: 62,
                min: 55,
                max: 75,
                source: _garmin,
              ),
              RecoveryMetricModel(
                kind: RecoveryMetricKind.restingHr,
                value: 58,
                min: 45,
                max: 55,
                source: _garmin,
              ),
              RecoveryMetricModel(
                kind: RecoveryMetricKind.sleep,
                value: 7 + 20 / 60,
                min: 7,
                max: 9,
                source: _garmin,
              ),
            ]
          : _manual,
    );
  }

  @override
  Future<RecoveryStatusModel> saveRecovery(RecoveryEntryModel entry) async {
    await _load(failSave);
    _manual = [
      RecoveryMetricModel(
        kind: RecoveryMetricKind.hrv,
        value: entry.hrv.toDouble(),
        min: 55,
        max: 75,
      ),
      RecoveryMetricModel(
        kind: RecoveryMetricKind.restingHr,
        value: entry.restingHr.toDouble(),
        min: 45,
        max: 55,
      ),
      RecoveryMetricModel(
        kind: RecoveryMetricKind.sleep,
        value: entry.sleepHours,
        min: 7,
        max: 9,
      ),
    ];
    return RecoveryStatusModel(hasDevice: hasDevice, metrics: _manual);
  }

  @override
  Future<WeekZonesModel> fetchWeekZones(DateTime weekStart) async {
    await _load(failZones);
    return const WeekZonesModel(
      maxHr: maxHr,
      zones: [
        HeartRateZoneModel(number: 1, fromBpm: 0, toBpm: 106, share: 0.20),
        HeartRateZoneModel(number: 2, fromBpm: 106, toBpm: 146, share: 0.45),
        HeartRateZoneModel(number: 3, fromBpm: 146, toBpm: 169, share: 0.15),
        HeartRateZoneModel(number: 4, fromBpm: 169, toBpm: 179, share: 0.10),
        HeartRateZoneModel(number: 5, fromBpm: 179, toBpm: 196, share: 0.07),
        HeartRateZoneModel(number: 6, fromBpm: 196, toBpm: 240, share: 0.03),
      ],
    );
  }
}
