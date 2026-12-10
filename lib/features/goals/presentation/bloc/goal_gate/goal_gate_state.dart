part of 'goal_gate_bloc.dart';

/// Página de la hoja: la búsqueda o «Carrera nueva».
enum GoalGateView { search, create }

enum GoalGateStatus { loading, ready, creating, failure }

/// Campos de «Carrera nueva».
enum NewGoalField { name, date, distance, city }

final class GoalGateState {
  const GoalGateState({
    required this.today,
    this.view = GoalGateView.search,
    this.status = GoalGateStatus.loading,
    this.query = '',
    this.results = const [],
    this.selected,
    this.chosen,
    this.similar = const [],
    this.name = '',
    this.date,
    this.distance = '',
    this.city = '',
    this.route,
    this.showErrors = false,
    this.failure,
    this.gpxFailure,
  });

  final DateTime today;
  final GoalGateView view;
  final GoalGateStatus status;
  final String query;
  final List<Goal> results;

  /// Objetivo marcado en la lista (tarjeta seleccionada).
  final Goal? selected;

  /// Objetivo elegido: la hoja se cierra y abre su detalle.
  final Goal? chosen;

  /// «¿Es alguna de estas?».
  final List<Goal> similar;
  final String name;
  final DateTime? date;
  final String distance;
  final String city;

  /// GPX agregado a la carrera nueva.
  final RaceRoute? route;
  final bool showErrors;
  final Failure? failure;
  final Failure? gpxFailure;

  bool get isLoading => status == GoalGateStatus.loading;
  bool get isCreating => status == GoalGateStatus.creating;

  /// Sin resultados para lo escrito: se ofrece crearlo.
  bool get noResults =>
      status == GoalGateStatus.ready &&
      results.isEmpty &&
      query.trim().isNotEmpty;

  /// El 409 del catálogo («Eso ya está en el catálogo…»).
  bool get alreadyInCatalog =>
      failure == const GoalFailure(GoalFailureType.alreadyInCatalog);

  GoalError? _error(NewGoalField f) => switch (f) {
    NewGoalField.name => GoalValidators.text(name),
    NewGoalField.date => GoalValidators.raceDate(date, today: today),
    NewGoalField.distance => GoalValidators.distance(distance),
    NewGoalField.city => GoalValidators.text(city),
  };

  GoalError? errorOf(NewGoalField f) => showErrors ? _error(f) : null;

  bool get isCreateValid => NewGoalField.values.every((f) => _error(f) == null);

  NewGoal toNewGoal() => NewGoal(
    name: name,
    date: date!,
    distanceKm: GoalValidators.parseDistance(distance)!,
    city: city,
    route: route,
  );

  GoalGateState copyWith({
    GoalGateView? view,
    GoalGateStatus? status,
    String? query,
    List<Goal>? results,
    Goal? Function()? selected,
    Goal? Function()? chosen,
    List<Goal>? similar,
    String? name,
    DateTime? Function()? date,
    String? distance,
    String? city,
    RaceRoute? Function()? route,
    bool? showErrors,
    Failure? Function()? failure,
    Failure? Function()? gpxFailure,
  }) => GoalGateState(
    today: today,
    view: view ?? this.view,
    status: status ?? this.status,
    query: query ?? this.query,
    results: results ?? this.results,
    selected: selected != null ? selected() : this.selected,
    chosen: chosen != null ? chosen() : this.chosen,
    similar: similar ?? this.similar,
    name: name ?? this.name,
    date: date != null ? date() : this.date,
    distance: distance ?? this.distance,
    city: city ?? this.city,
    route: route != null ? route() : this.route,
    showErrors: showErrors ?? this.showErrors,
    failure: failure != null ? failure() : this.failure,
    gpxFailure: gpxFailure != null ? gpxFailure() : this.gpxFailure,
  );
}
