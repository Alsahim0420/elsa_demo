/// Métricas de «Recuperación».
enum RecoveryMetricKind { hrv, restingHr, sleep }

/// Dónde cae el valor contra su rango.
enum RangePosition { below, within, above }

/// Métrica de recuperación con su rango normal y de dónde viene.
class RecoveryMetric {
  const RecoveryMetric({
    required this.kind,
    required this.value,
    required this.min,
    required this.max,
    required this.source,
  });

  final RecoveryMetricKind kind;

  /// HRV en ms, FC en reposo en ppm, sueño en horas.
  final double value;
  final double min;
  final double max;

  /// «Garmin Health»; `null` si se ingresó a mano.
  final String? source;

  RangePosition get position => value < min
      ? RangePosition.below
      : value > max
      ? RangePosition.above
      : RangePosition.within;
}

/// Recuperación de hoy. Sin dispositivo y sin datos a mano, [metrics] está
/// vacío y se piden.
class RecoveryStatus {
  const RecoveryStatus({required this.hasDevice, this.metrics = const []});

  final bool hasDevice;
  final List<RecoveryMetric> metrics;

  bool get hasData => metrics.isNotEmpty;
}

/// Lo que la persona ingresa a mano en «Completa tus métricas».
class RecoveryEntry {
  const RecoveryEntry({
    required this.sleepHours,
    required this.restingHr,
    required this.hrv,
  });

  final double sleepHours;
  final int restingHr;
  final int hrv;
}
