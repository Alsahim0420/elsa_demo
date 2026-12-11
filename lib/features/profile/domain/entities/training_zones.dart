/// Deportes del perfil (zonas y deporte principal).
enum ProfileSport { cycling, running, swimming }

/// Con qué se miden las zonas.
enum ZoneMetric { power, heartRate }

/// «Estimadas» (las calcula ELSA) o «Propias» (las ajustó la persona).
enum ZoneSource { estimated, custom }

/// Una zona: de [from] a [to], ambos incluidos. La primera no tiene límite
/// inferior («Menos de 132 W») y la última no tiene superior («Más de
/// 288 W»).
class ZoneRange {
  const ZoneRange({this.from, this.to});

  final int? from;
  final int? to;

  ZoneRange copyWith({int? Function()? from, int? Function()? to}) => ZoneRange(
    from: from != null ? from() : this.from,
    to: to != null ? to() : this.to,
  );

  @override
  bool operator ==(Object other) =>
      other is ZoneRange && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'ZoneRange($from–$to)';
}

/// Zonas de un deporte y una métrica, con su umbral de referencia (FTP en
/// vatios o umbral de FC en lpm).
class ZoneSet {
  const ZoneSet({
    required this.sport,
    required this.metric,
    required this.threshold,
    required this.estimatedThreshold,
    required this.zones,
    required this.source,
    required this.updatedAt,
  });

  /// Las zonas propias se revisan cada 90 días («Revisa tus zonas»).
  static const reviewAfter = Duration(days: 90);

  final ProfileSport sport;
  final ZoneMetric metric;
  final int threshold;

  /// El umbral que estima ELSA (al restablecer se vuelve a él).
  final int estimatedThreshold;
  final List<ZoneRange> zones;
  final ZoneSource source;
  final DateTime updatedAt;

  bool needsReview(DateTime now) =>
      source == ZoneSource.custom && now.difference(updatedAt) > reviewAfter;

  ZoneSet copyWith({
    int? threshold,
    int? estimatedThreshold,
    List<ZoneRange>? zones,
    ZoneSource? source,
    DateTime? updatedAt,
  }) => ZoneSet(
    sport: sport,
    metric: metric,
    threshold: threshold ?? this.threshold,
    estimatedThreshold: estimatedThreshold ?? this.estimatedThreshold,
    zones: zones ?? this.zones,
    source: source ?? this.source,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

/// Todas las zonas de la persona. Por ahora solo hay de ciclismo.
class TrainingZones {
  const TrainingZones([this.sets = const []]);

  final List<ZoneSet> sets;

  ZoneSet? of(ProfileSport sport, ZoneMetric metric) =>
      sets.where((z) => z.sport == sport && z.metric == metric).firstOrNull;

  bool hasSport(ProfileSport sport) => sets.any((z) => z.sport == sport);

  bool needsReview(DateTime now) => sets.any((z) => z.needsReview(now));

  /// Cambia (o agrega) el conjunto de [set].
  TrainingZones put(ZoneSet set) => TrainingZones(
    [
      for (final z in sets)
        if (z.sport != set.sport || z.metric != set.metric) z,
      set,
    ]..sort((a, b) => a.metric.index.compareTo(b.metric.index)),
  );
}
