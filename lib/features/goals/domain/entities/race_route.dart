/// Punto del perfil de una ruta: kilómetro y altura.
class RoutePoint {
  const RoutePoint(this.distanceKm, this.elevationM);
  final double distanceKm;
  final double elevationM;
}

/// Recorrido de una carrera: del catálogo, propuesto o de un GPX.
class RaceRoute {
  const RaceRoute({
    required this.name,
    required this.distanceKm,
    this.id,
    this.elevationGainM,
    this.profile = const [],
  });

  final String? id;
  final String name;
  final double distanceKm;

  /// Desnivel positivo (m D+). `null` si el GPX no trae altimetría: no se
  /// inventa.
  final int? elevationGainM;

  /// Perfil de altura para dibujar; vacío si no hay altimetría.
  final List<RoutePoint> profile;

  bool get hasProfile => elevationGainM != null && profile.length >= 2;
}

/// De dónde salió el GPX: un archivo de ruta o una actividad grabada (trae
/// horas en cada punto).
enum GpxSource { route, activity }

/// GPX leído y aceptado.
class GpxImport {
  const GpxImport({required this.route, required this.source});
  final RaceRoute route;
  final GpxSource source;
}
