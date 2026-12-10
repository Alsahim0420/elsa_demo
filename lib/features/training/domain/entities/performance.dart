/// Estado del día según la Forma, de menos a más carga (escala de 4 tramos
/// de «Rendimiento»: de «Recuperando» a «Entrenando fuerte»).
enum Readiness { recovering, optimal, productive, strained }

/// Tramo del ACWR (carga aguda contra crónica).
enum AcwrBand {
  /// Menos de 0,8: «Bajo carga».
  low,

  /// De 0,8 a 1,3.
  optimal,

  /// De 1,3 a 1,5.
  high,

  /// Más de 1,5.
  veryHigh;

  static AcwrBand of(double acwr) => acwr < 0.8
      ? low
      : acwr <= 1.3
      ? optimal
      : acwr <= 1.5
      ? high
      : veryHigh;
}

/// Rendimiento de un día: estado, Fitness (CTL), Fatiga (ATL), Forma (TSB),
/// ACWR y ramp-up (TSS por semana).
class PerformanceSnapshot {
  const PerformanceSnapshot({
    required this.readiness,
    required this.fitness,
    required this.fatigue,
    required this.form,
    required this.acwr,
    required this.rampUp,
  });

  final Readiness readiness;
  final int fitness;
  final int fatigue;
  final int form;
  final double acwr;
  final int rampUp;

  AcwrBand get acwrBand => AcwrBand.of(acwr);
}

/// Periodo de «Gestión del rendimiento».
enum TrendRange {
  days15(15),
  days30(30),
  days90(90);

  const TrendRange(this.days);
  final int days;
}

/// Un día de la serie de «Gestión del rendimiento».
class PerformancePoint {
  const PerformancePoint({
    required this.date,
    required this.fitness,
    required this.fatigue,
    required this.form,
    required this.acwr,
  });

  final DateTime date;
  final double fitness;
  final double fatigue;
  final double form;
  final double acwr;
}
