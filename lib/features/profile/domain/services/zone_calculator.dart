import '../entities/training_zones.dart';

/// Cálculo puro de zonas a partir del umbral de referencia.
///
/// - **Potencia** (de Penpot, PER-012): zonas de Coggan sobre el FTP (Allen
///   y Coggan, «Training and Racing with a Power Meter»): Z1 menos del 55 %,
///   Z2 56–75 %, Z3 76–90 %, Z4 91–105 %, Z5 106–120 % y Z6 más del 120 %.
///   Con FTP 240 W da 132 · 180 · 216 · 252 · 288, como en el diseño.
/// - **Frecuencia cardiaca** (propuesto, no está en Penpot): zonas de
///   Coggan sobre el umbral de FC (LTHR): Z1 menos del 68 %, Z2 69–83 %,
///   Z3 84–94 %, Z4 95–105 % y Z5 más del 105 %.
///
/// Redondeo (el que cuadra con el diseño): el comienzo de Z2 se redondea
/// hacia arriba, el final de cada zona hacia abajo, y cada zona empieza en
/// el final de la anterior + 1. Se calcula con enteros para no arrastrar
/// errores de coma flotante.
abstract final class ZoneCalculator {
  /// Porcentajes: comienzo de Z2 y final de Z2…Z(n-1).
  static const powerPercents = [55, 75, 90, 105, 120];
  static const heartRatePercents = [68, 83, 94, 105];

  static List<int> percentsOf(ZoneMetric metric) => switch (metric) {
    ZoneMetric.power => powerPercents,
    ZoneMetric.heartRate => heartRatePercents,
  };

  /// Número de zonas (6 de potencia, 5 de FC).
  static int countOf(ZoneMetric metric) => percentsOf(metric).length + 1;

  static List<ZoneRange> calculate(ZoneMetric metric, int threshold) {
    final p = percentsOf(metric);
    final secondStart = (threshold * p.first + 99) ~/ 100;
    final ends = [for (final x in p.skip(1)) threshold * x ~/ 100];
    final zones = <ZoneRange>[ZoneRange(to: secondStart - 1)];
    var from = secondStart;
    for (final end in ends) {
      zones.add(ZoneRange(from: from, to: end));
      from = end + 1;
    }
    zones.add(ZoneRange(from: from));
    return zones;
  }

  /// Mueve el final de la zona [index] a [to]; la siguiente empieza en
  /// [to] + 1 para que sigan contiguas.
  static List<ZoneRange> withEnd(List<ZoneRange> zones, int index, int to) => [
    for (var i = 0; i < zones.length; i++)
      if (i == index)
        zones[i].copyWith(to: () => to)
      else if (i == index + 1)
        zones[i].copyWith(from: () => to + 1)
      else
        zones[i],
  ];
}
