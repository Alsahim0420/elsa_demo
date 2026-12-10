/// Zona de frecuencia cardíaca con su rango y el tiempo de la semana en ella.
class HeartRateZone {
  const HeartRateZone({
    required this.number,
    required this.fromBpm,
    required this.toBpm,
    required this.share,
  });

  /// De 1 a 6.
  final int number;
  final int fromBpm;
  final int toBpm;

  /// Parte del tiempo de la semana, de 0 a 1.
  final double share;
}

/// «Zonas de esfuerzo» de una semana.
class WeekZones {
  const WeekZones({required this.maxHr, required this.zones});

  final int maxHr;
  final List<HeartRateZone> zones;
}
