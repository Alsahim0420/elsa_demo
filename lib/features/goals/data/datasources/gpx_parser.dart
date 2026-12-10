import 'dart:convert';
import 'dart:math' as math;

import '../../domain/entities/race_route.dart';
import 'goals_exception.dart';
import 'gpx_file_source.dart';

/// Lee un GPX (rutas `rtept` o tracks `trkpt`) sin paquetes extra.
///
/// - Distancia con la fórmula de haversine.
/// - Desnivel positivo solo si todos los puntos traen `<ele>`: si no, el
///   perfil queda vacío y no se inventa.
/// - Si los puntos traen `<time>`, es una actividad grabada.
/// - Más de [maxBytes], sin puntos o que no sea GPX: `gpxInvalid`.
abstract final class GpxParser {
  static const maxBytes = 10 * 1024 * 1024;

  /// Puntos del perfil que se guardan para dibujar.
  static const maxProfilePoints = 80;

  static final _point = RegExp(
    r'<(trkpt|rtept)\b([^>]*?)(?:/>|>(.*?)</\1>)',
    dotAll: true,
  );
  static final _lat = RegExp(r'''lat\s*=\s*["']([-\d.]+)["']''');
  static final _lon = RegExp(r'''lon\s*=\s*["']([-\d.]+)["']''');
  static final _ele = RegExp(r'<ele>\s*([-\d.]+)\s*</ele>');
  static final _name = RegExp(r'<name>\s*([^<]+?)\s*</name>');

  static GpxImport parse(PickedGpx file) {
    final bytes = file.bytes;
    if (bytes == null || file.size > maxBytes) _invalid();
    final text = utf8.decode(bytes, allowMalformed: true);
    if (!text.contains('<gpx')) _invalid();

    final lats = <double>[], lons = <double>[], eles = <double?>[];
    var timed = false;
    for (final m in _point.allMatches(text)) {
      final attrs = m[2] ?? '';
      final body = m[3] ?? '';
      final lat = double.tryParse(_lat.firstMatch(attrs)?[1] ?? '');
      final lon = double.tryParse(_lon.firstMatch(attrs)?[1] ?? '');
      if (lat == null || lon == null) continue;
      lats.add(lat);
      lons.add(lon);
      eles.add(double.tryParse(_ele.firstMatch(body)?[1] ?? ''));
      if (body.contains('<time>')) timed = true;
    }
    if (lats.length < 2) _invalid();

    final distances = <double>[0];
    for (var i = 1; i < lats.length; i++) {
      distances.add(
        distances.last +
            _haversineKm(lats[i - 1], lons[i - 1], lats[i], lons[i]),
      );
    }
    final total = distances.last;
    if (total <= 0) _invalid();

    final hasElevation = eles.every((e) => e != null);
    int? gain;
    var profile = const <RoutePoint>[];
    if (hasElevation) {
      var up = 0.0;
      for (var i = 1; i < eles.length; i++) {
        final d = eles[i]! - eles[i - 1]!;
        if (d > 0) up += d;
      }
      gain = up.round();
      final step = math.max(1, (lats.length / maxProfilePoints).ceil());
      profile = [
        for (var i = 0; i < lats.length; i += step)
          RoutePoint(distances[i], eles[i]!),
        if ((lats.length - 1) % step != 0)
          RoutePoint(distances.last, eles.last!),
      ];
    }

    final name = _name.firstMatch(text)?[1] ?? _baseName(file.name);
    return GpxImport(
      route: RaceRoute(
        name: name,
        distanceKm: double.parse(total.toStringAsFixed(1)),
        elevationGainM: gain,
        profile: profile,
      ),
      source: timed ? GpxSource.activity : GpxSource.route,
    );
  }

  static Never _invalid() =>
      throw const GoalsException(GoalsException.gpxInvalid);

  static String _baseName(String file) {
    final dot = file.lastIndexOf('.');
    return dot > 0 ? file.substring(0, dot) : file;
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    return 2 * r * math.asin(math.sqrt(a));
  }
}
