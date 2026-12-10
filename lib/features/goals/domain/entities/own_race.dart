import 'goal.dart';
import 'race_route.dart';

/// Hora de largada (24 h).
class RaceStartTime {
  const RaceStartTime(this.hour, this.minute);
  final int hour;
  final int minute;

  @override
  bool operator ==(Object other) =>
      other is RaceStartTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}

/// «Mi propia carrera»: una carrera que la persona arma a mano.
class OwnRace {
  const OwnRace({
    required this.name,
    required this.date,
    required this.sport,
    required this.distanceKm,
    required this.startTime,
    this.route,
    this.elevationGainM,
  });

  final String name;
  final DateTime date;
  final GoalSport sport;
  final double distanceKm;
  final RaceStartTime startTime;

  /// Ruta propuesta elegida o GPX subido.
  final RaceRoute? route;

  /// Desnivel escrito a mano cuando no se encontró la carrera.
  final int? elevationGainM;
}

/// Carrera guardada como evento en la semana de la persona.
class SavedRace {
  const SavedRace({
    required this.goal,
    required this.startTime,
    required this.weekHours,
    required this.planOpensOn,
  });

  /// La carrera como objetivo propio (ya unido).
  final Goal goal;
  final RaceStartTime startTime;

  /// Horas planeadas de lunes a domingo («Tu semana»).
  final List<double> weekHours;

  /// Día en que se abre el plan de carrera.
  final DateTime planOpensOn;

  double get weekTotal => weekHours.fold(0, (a, b) => a + b);
}
