part of 'own_race_bloc.dart';

sealed class OwnRaceEvent {
  const OwnRaceEvent();
}

final class OwnRaceNameChanged extends OwnRaceEvent {
  const OwnRaceNameChanged(this.name);
  final String name;
}

final class OwnRaceDateChanged extends OwnRaceEvent {
  const OwnRaceDateChanged(this.date);
  final DateTime date;
}

final class OwnRaceSportChanged extends OwnRaceEvent {
  const OwnRaceSportChanged(this.sport);
  final GoalSport sport;
}

final class OwnRaceDistanceChanged extends OwnRaceEvent {
  const OwnRaceDistanceChanged(this.text);
  final String text;
}

final class OwnRaceStartTimeChanged extends OwnRaceEvent {
  const OwnRaceStartTimeChanged(this.text);
  final String text;
}

/// «Desnivel (m D+)» cuando no se encontró la carrera.
final class OwnRaceElevationChanged extends OwnRaceEvent {
  const OwnRaceElevationChanged(this.text);
  final String text;
}

/// «Buscar ruta».
final class OwnRaceRouteSearchRequested extends OwnRaceEvent {
  const OwnRaceRouteSearchRequested();
}

/// Una de las rutas propuestas.
final class OwnRaceRouteSelected extends OwnRaceEvent {
  const OwnRaceRouteSelected(this.route);
  final RaceRoute route;
}

/// «Agregar la ruta (GPX)».
final class OwnRaceGpxRequested extends OwnRaceEvent {
  const OwnRaceGpxRequested();
}

/// «Guardar».
final class OwnRaceSubmitted extends OwnRaceEvent {
  const OwnRaceSubmitted();
}
