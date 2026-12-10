import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/goal.dart';
import '../../../domain/entities/goal_failure.dart';
import '../../../domain/entities/own_race.dart';
import '../../../domain/entities/race_plan.dart';
import '../../../domain/entities/race_route.dart';
import '../../../domain/usecases/generate_race_plan.dart';
import '../../../domain/usecases/get_athlete_weight.dart';
import '../../../domain/usecases/import_gpx.dart';
import '../../../domain/usecases/save_own_race.dart';
import '../../../domain/usecases/search_race_routes.dart';
import '../../../domain/validators/goal_validators.dart';

part 'own_race_event.dart';
part 'own_race_state.dart';

/// `OBJ-017/012 · Mi propia carrera`: datos de la carrera, ruta (buscada o
/// GPX), «Guardar» → «Generando tu plan» → evento guardado en la semana.
class OwnRaceBloc extends Bloc<OwnRaceEvent, OwnRaceState> {
  OwnRaceBloc({
    required this._searchRaceRoutes,
    required this._importGpx,
    required this._saveOwnRace,
    required this._generateRacePlan,
    required this._getAthleteWeight,
    DateTime Function() now = DateTime.now,
  }) : super(OwnRaceState(today: now())) {
    on<OwnRaceNameChanged>(
      (e, emit) => emit(
        state.copyWith(
          name: e.name,
          routeSearch: RouteSearchStatus.idle,
          routes: const [],
          route: () => state.gpx?.route,
        ),
      ),
    );
    on<OwnRaceDateChanged>(
      (e, emit) => emit(state.copyWith(date: () => e.date)),
    );
    on<OwnRaceSportChanged>((e, emit) => emit(state.copyWith(sport: e.sport)));
    on<OwnRaceDistanceChanged>(
      (e, emit) => emit(state.copyWith(distance: e.text)),
    );
    on<OwnRaceStartTimeChanged>(
      (e, emit) => emit(state.copyWith(startTime: e.text)),
    );
    on<OwnRaceElevationChanged>(
      (e, emit) => emit(state.copyWith(elevation: e.text)),
    );
    on<OwnRaceRouteSearchRequested>(_onSearch);
    on<OwnRaceRouteSelected>(
      (e, emit) => emit(
        state.copyWith(
          route: () => e.route,
          distance: GoalValidators.formatDistance(e.route.distanceKm),
        ),
      ),
    );
    on<OwnRaceGpxRequested>(_onGpx);
    on<OwnRaceSubmitted>(_onSubmitted);
  }

  final SearchRaceRoutes _searchRaceRoutes;
  final ImportGpx _importGpx;
  final SaveOwnRace _saveOwnRace;
  final GenerateRacePlan _generateRacePlan;
  final GetAthleteWeight _getAthleteWeight;

  Future<void> _onSearch(
    OwnRaceRouteSearchRequested e,
    Emitter<OwnRaceState> emit,
  ) async {
    if (state.name.trim().isEmpty) {
      emit(state.copyWith(showNameError: true));
      return;
    }
    emit(state.copyWith(routeSearch: RouteSearchStatus.searching));
    final result = await _searchRaceRoutes(state.name);
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        routeSearch: RouteSearchStatus.found,
        routes: value,
      ),
      Err(failure: GoalFailure(type: GoalFailureType.raceNotFound)) =>
        state.copyWith(routeSearch: RouteSearchStatus.notFound),
      Err(failure: GoalFailure(type: GoalFailureType.unsupportedFormat)) =>
        state.copyWith(routeSearch: RouteSearchStatus.unsupported),
      Err(:final failure) => state.copyWith(
        routeSearch: RouteSearchStatus.idle,
        failure: () => failure,
      ),
    });
  }

  Future<void> _onGpx(OwnRaceGpxRequested e, Emitter<OwnRaceState> emit) async {
    emit(state.copyWith(gpxFailure: () => null));
    final result = await _importGpx(const NoParams());
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        gpx: () => value,
        route: () => value.route,
        distance: GoalValidators.formatDistance(value.route.distanceKm),
      ),
      Err(failure: GoalFailure(type: GoalFailureType.cancelled)) => state,
      Err(:final failure) => state.copyWith(gpxFailure: () => failure),
    });
  }

  Future<void> _onSubmitted(
    OwnRaceSubmitted e,
    Emitter<OwnRaceState> emit,
  ) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;
    emit(state.copyWith(status: OwnRaceStatus.generating, failure: () => null));
    final saved = await _saveOwnRace(state.toOwnRace());
    if (saved case Err(:final failure)) {
      emit(
        state.copyWith(status: OwnRaceStatus.editing, failure: () => failure),
      );
      return;
    }
    final race = (saved as Ok<SavedRace>).value;
    final weight = await _getAthleteWeight(const NoParams());
    final plan = await _generateRacePlan(
      RacePlanRequest(
        goalId: race.goal.id,
        weightKg:
            weight.fold((w) => w, (_) => null) ??
            GoalValidators.defaultWeightKg,
        route: state.route,
      ),
    );
    emit(switch (plan) {
      Ok() => state.copyWith(status: OwnRaceStatus.saved, saved: () => race),
      Err(:final failure) => state.copyWith(
        status: OwnRaceStatus.editing,
        failure: () => failure,
      ),
    });
  }
}
