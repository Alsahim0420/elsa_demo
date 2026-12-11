import 'dart:math' as math;

import '../../../profile/domain/entities/training_zones.dart';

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

  /// Las mismas semanas con los límites de las zonas de FC del perfil
  /// (fuente única). Si el perfil tiene menos zonas, el tiempo de las que
  /// sobran se suma a la última; la primera empieza en 0 y la última
  /// termina en la FC máxima.
  WeekZones withBounds(List<ZoneRange> bounds) {
    if (bounds.isEmpty) return this;
    final n = bounds.length;
    return WeekZones(
      maxHr: maxHr,
      zones: [
        for (var i = 0; i < n; i++)
          HeartRateZone(
            number: i + 1,
            fromBpm: bounds[i].from ?? 0,
            toBpm: bounds[i].to ?? math.max(maxHr, bounds[i].from ?? 0),
            share: i < n - 1
                ? (i < zones.length ? zones[i].share : 0)
                : zones.skip(i).fold(0, (sum, z) => sum + z.share),
          ),
      ],
    );
  }
}
