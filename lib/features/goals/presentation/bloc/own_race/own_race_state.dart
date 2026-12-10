part of 'own_race_bloc.dart';

enum OwnRaceStatus { editing, generating, saved }

/// «Buscar ruta»: sin buscar, buscando, rutas propuestas, carrera no
/// encontrada (se escriben distancia y desnivel) o por etapas/multideporte.
enum RouteSearchStatus { idle, searching, found, notFound, unsupported }

enum OwnRaceField { name, date, distance, startTime, elevation }

final class OwnRaceState {
  const OwnRaceState({
    required this.today,
    this.name = '',
    this.date,
    this.sport = GoalSport.cycling,
    this.distance = '',
    this.startTime = '',
    this.elevation = '',
    this.routeSearch = RouteSearchStatus.idle,
    this.routes = const [],
    this.route,
    this.gpx,
    this.status = OwnRaceStatus.editing,
    this.saved,
    this.showErrors = false,
    this.showNameError = false,
    this.failure,
    this.gpxFailure,
  });

  final DateTime today;
  final String name;
  final DateTime? date;
  final GoalSport sport;
  final String distance;
  final String startTime;
  final String elevation;
  final RouteSearchStatus routeSearch;

  /// Rutas propuestas por «Buscar ruta».
  final List<RaceRoute> routes;

  /// Ruta elegida (propuesta o GPX).
  final RaceRoute? route;

  /// GPX subido y aceptado.
  final GpxImport? gpx;
  final OwnRaceStatus status;
  final SavedRace? saved;
  final bool showErrors;

  /// «Buscar ruta» sin nombre: marca solo el nombre.
  final bool showNameError;
  final Failure? failure;
  final Failure? gpxFailure;

  bool get isGenerating => status == OwnRaceStatus.generating;
  bool get isSearching => routeSearch == RouteSearchStatus.searching;

  /// Etapas o multideporte: no se puede guardar.
  bool get isUnsupported => routeSearch == RouteSearchStatus.unsupported;

  /// No se encontró la carrera y no hay ruta: se pide el desnivel.
  bool get asksElevation =>
      routeSearch == RouteSearchStatus.notFound && route == null;

  GoalError? _error(OwnRaceField f) => switch (f) {
    OwnRaceField.name => GoalValidators.text(name),
    OwnRaceField.date => GoalValidators.raceDate(date, today: today),
    OwnRaceField.distance => GoalValidators.distance(distance),
    OwnRaceField.startTime => GoalValidators.startTime(startTime),
    OwnRaceField.elevation =>
      asksElevation ? GoalValidators.elevation(elevation) : null,
  };

  GoalError? errorOf(OwnRaceField f) =>
      showErrors || (f == OwnRaceField.name && showNameError)
      ? _error(f)
      : null;

  bool get isValid =>
      !isUnsupported && OwnRaceField.values.every((f) => _error(f) == null);

  OwnRace toOwnRace() => OwnRace(
    name: name,
    date: date!,
    sport: sport,
    distanceKm: GoalValidators.parseDistance(distance)!,
    startTime: GoalValidators.parseTime(startTime)!,
    route: route,
    elevationGainM: asksElevation
        ? GoalValidators.parseElevation(elevation)
        : null,
  );

  OwnRaceState copyWith({
    String? name,
    DateTime? Function()? date,
    GoalSport? sport,
    String? distance,
    String? startTime,
    String? elevation,
    RouteSearchStatus? routeSearch,
    List<RaceRoute>? routes,
    RaceRoute? Function()? route,
    GpxImport? Function()? gpx,
    OwnRaceStatus? status,
    SavedRace? Function()? saved,
    bool? showErrors,
    bool? showNameError,
    Failure? Function()? failure,
    Failure? Function()? gpxFailure,
  }) => OwnRaceState(
    today: today,
    name: name ?? this.name,
    date: date != null ? date() : this.date,
    sport: sport ?? this.sport,
    distance: distance ?? this.distance,
    startTime: startTime ?? this.startTime,
    elevation: elevation ?? this.elevation,
    routeSearch: routeSearch ?? this.routeSearch,
    routes: routes ?? this.routes,
    route: route != null ? route() : this.route,
    gpx: gpx != null ? gpx() : this.gpx,
    status: status ?? this.status,
    saved: saved != null ? saved() : this.saved,
    showErrors: showErrors ?? this.showErrors,
    showNameError: showNameError ?? this.showNameError,
    failure: failure != null ? failure() : this.failure,
    gpxFailure: gpxFailure != null ? gpxFailure() : this.gpxFailure,
  );
}
