import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/data/datasources/goals_athlete_data_source.dart';
import 'package:app_elsa_360/features/goals/data/datasources/gpx_file_source.dart';
import 'package:app_elsa_360/features/goals/data/repositories/goals_repository_impl.dart';

import '../billing/billing_test_helpers.dart';

/// Jueves 10 de diciembre de 2026, 9:00 (como en Penpot).
final testNow = DateTime(2026, 12, 10, 9);

/// GPX de [points] puntos hacia el norte (~0,33 km entre puntos). Con
/// [elevation] sube y baja en dientes de sierra; con [timed] es una
/// actividad grabada.
String sampleGpx({
  int points = 50,
  bool elevation = true,
  bool timed = false,
  String name = 'Ruta de prueba',
}) {
  final b = StringBuffer(
    '<?xml version="1.0"?><gpx version="1.1"><trk><name>$name</name><trkseg>',
  );
  for (var i = 0; i < points; i++) {
    b.write('<trkpt lat="${6.2 + i * 0.003}" lon="-75.5">');
    if (elevation) b.write('<ele>${1500 + (i % 10) * 10}</ele>');
    if (timed) b.write('<time>2026-11-0${1 + i % 9}T06:00:00Z</time>');
    b.write('</trkpt>');
  }
  b.write('</trkseg></trk></gpx>');
  return b.toString();
}

PickedGpx pickedGpx({bool elevation = true, bool timed = false}) =>
    PickedGpx.text('ruta.gpx', sampleGpx(elevation: elevation, timed: timed));

/// Peso y plan del onboarding, sin onboarding.
class StubAthlete implements GoalsAthleteDataSource {
  StubAthlete({this.weightKg = 68, this.currentPlanName = 'Mantener la forma'});

  @override
  double? weightKg;

  @override
  String? currentPlanName;
}

/// Repositorio real con fuentes simuladas sin latencia. El simulador lee
/// Pro de [billing] (Freemium por defecto; `billing.setPro(true)` compra).
class GoalsWorld {
  GoalsWorld({bool pro = false}) : billing = StubBilling(pro: pro) {
    remote = FakeGoalsRemoteDataSource(
      latency: Duration.zero,
      isPro: () => billing.pro,
      now: () => testNow,
    );
  }

  final StubBilling billing;
  late final FakeGoalsRemoteDataSource remote;
  final gpx = FakeGpxFileSource();
  final athlete = StubAthlete();

  late final repository = GoalsRepositoryImpl(
    remote: remote,
    gpxFiles: gpx,
    athlete: athlete,
  );
}

/// Espera a que [stream] emita un estado que cumpla [test].
Future<S> until<S>(Stream<S> stream, bool Function(S) test) =>
    stream.firstWhere(test).timeout(const Duration(seconds: 2));

/// GPX que no es GPX.
extension InvalidGpx on PickedGpx {
  PickedGpx copyAsInvalid() => PickedGpx.text(name, 'no es un gpx');
}
