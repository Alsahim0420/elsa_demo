import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/goal.dart';
import '../../../domain/entities/goal_failure.dart';
import '../../../domain/entities/race_plan.dart';
import '../../../domain/entities/race_route.dart';
import '../../../domain/usecases/generate_race_plan.dart';
import '../../../domain/usecases/get_athlete_weight.dart';
import '../../../domain/usecases/get_goal.dart';
import '../../../domain/usecases/import_gpx.dart';
import '../../../domain/validators/goal_validators.dart';

part 'race_plan_setup_event.dart';
part 'race_plan_setup_state.dart';

/// `OBJ-018 · Datos del plan de carrera`: recorrido (GPX o patrón del
/// catálogo), peso y «Generar mi plan».
class RacePlanSetupBloc extends Bloc<RacePlanSetupEvent, RacePlanSetupState> {
  RacePlanSetupBloc({
    required this._getGoal,
    required this._getAthleteWeight,
    required this._importGpx,
    required this._generateRacePlan,
  }) : super(const RacePlanSetupState()) {
    on<RacePlanSetupStarted>(_onStarted);
    on<RacePlanSetupWeightChanged>(
      (e, emit) => emit(state.copyWith(weightKg: () => e.kg)),
    );
    on<RacePlanSetupGpxRequested>(_onGpx);
    on<RacePlanSetupSubmitted>(_onSubmitted);
  }

  final GetGoal _getGoal;
  final GetAthleteWeight _getAthleteWeight;
  final ImportGpx _importGpx;
  final GenerateRacePlan _generateRacePlan;

  Future<void> _onStarted(
    RacePlanSetupStarted e,
    Emitter<RacePlanSetupState> emit,
  ) async {
    emit(
      state.copyWith(
        goalId: e.goalId,
        status: RacePlanSetupStatus.loading,
        failure: () => null,
      ),
    );
    final goal = await _getGoal(e.goalId);
    final weight = await _getAthleteWeight(const NoParams());
    emit(switch (goal) {
      Ok(:final value) => state.copyWith(
        status: RacePlanSetupStatus.ready,
        goal: () => value,
        weightKg: () => weight.fold((w) => w, (_) => null),
      ),
      Err(:final failure) => state.copyWith(
        status: RacePlanSetupStatus.failure,
        failure: () => failure,
      ),
    });
  }

  Future<void> _onGpx(
    RacePlanSetupGpxRequested e,
    Emitter<RacePlanSetupState> emit,
  ) async {
    emit(state.copyWith(gpxFailure: () => null));
    final result = await _importGpx(const NoParams());
    emit(switch (result) {
      Ok(:final value) => state.copyWith(gpx: () => value),
      Err(failure: GoalFailure(type: GoalFailureType.cancelled)) => state,
      Err(:final failure) => state.copyWith(gpxFailure: () => failure),
    });
  }

  Future<void> _onSubmitted(
    RacePlanSetupSubmitted e,
    Emitter<RacePlanSetupState> emit,
  ) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;
    emit(
      state.copyWith(
        status: RacePlanSetupStatus.generating,
        failure: () => null,
      ),
    );
    final result = await _generateRacePlan(
      RacePlanRequest(
        goalId: state.goalId,
        weightKg: state.weightKg!,
        route: state.gpx?.route,
      ),
    );
    emit(switch (result) {
      Ok() => state.copyWith(status: RacePlanSetupStatus.generated),
      Err(:final failure) => state.copyWith(
        status: RacePlanSetupStatus.ready,
        failure: () => failure,
      ),
    });
  }
}
