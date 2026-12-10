import 'package:app_elsa_360/features/goals/data/datasources/goals_exception.dart';
import 'package:app_elsa_360/features/goals/data/datasources/gpx_file_source.dart';
import 'package:app_elsa_360/features/goals/data/datasources/gpx_parser.dart';
import 'package:app_elsa_360/features/goals/domain/entities/race_route.dart';
import 'package:flutter_test/flutter_test.dart';

import 'goals_test_helpers.dart';

void main() {
  Matcher invalid() => throwsA(
    isA<GoalsException>().having(
      (e) => e.code,
      'code',
      GoalsException.gpxInvalid,
    ),
  );

  test('ruta con altimetría: distancia, desnivel y perfil', () {
    final r = GpxParser.parse(pickedGpx());
    expect(r.source, GpxSource.route);
    expect(r.route.name, 'Ruta de prueba');
    // 49 tramos de 0,003° de latitud ≈ 16,3 km.
    expect(r.route.distanceKm, closeTo(16.3, 0.2));
    // 5 subidas de 90 m (dientes de sierra de 10 puntos) = 450 m D+.
    expect(r.route.elevationGainM, 450);
    expect(r.route.hasProfile, isTrue);
    expect(
      r.route.profile.length,
      lessThanOrEqualTo(GpxParser.maxProfilePoints + 1),
    );
  });

  test('sin altimetría no inventa el desnivel', () {
    final r = GpxParser.parse(pickedGpx(elevation: false));
    expect(r.route.elevationGainM, isNull);
    expect(r.route.profile, isEmpty);
    expect(r.route.hasProfile, isFalse);
  });

  test('con horas en los puntos es una actividad', () {
    expect(GpxParser.parse(pickedGpx(timed: true)).source, GpxSource.activity);
  });

  test('rutas rtept autocerradas y nombre del archivo si no trae <name>', () {
    const gpx =
        '<gpx><rte><rtept lat="6.2" lon="-75.5"/><rtept lat="6.3" lon="-75.5"/></rte></gpx>';
    final r = GpxParser.parse(PickedGpx.text('guatape.gpx', gpx));
    expect(r.route.name, 'guatape');
    expect(r.route.distanceKm, closeTo(11.1, 0.1));
  });

  test('rechaza lo que no es GPX, sin puntos o de más de 10 MB', () {
    expect(() => GpxParser.parse(PickedGpx.text('a.gpx', 'hola')), invalid());
    expect(
      () => GpxParser.parse(PickedGpx.text('a.gpx', '<gpx></gpx>')),
      invalid(),
    );
    expect(
      () => GpxParser.parse(
        const PickedGpx(name: 'a.gpx', size: GpxParser.maxBytes + 1),
      ),
      invalid(),
    );
  });
}
