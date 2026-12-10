import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/goal.dart';
import '../../../domain/entities/goal_failure.dart';
import '../../../domain/entities/race_route.dart';
import '../../../domain/usecases/create_goal.dart';
import '../../../domain/usecases/find_similar_goals.dart';
import '../../../domain/usecases/import_gpx.dart';
import '../../../domain/usecases/search_goals.dart';
import '../../../domain/validators/goal_validators.dart';

part 'goal_gate_event.dart';
part 'goal_gate_state.dart';

/// `OBJ-006 · Puerta del objetivo`: buscar en el catálogo, elegir y
/// continuar; si no está, «Crear «X» con sugerencias» (carrera nueva).
class GoalGateBloc extends Bloc<GoalGateEvent, GoalGateState> {
  GoalGateBloc({
    required this._searchGoals,
    required this._findSimilarGoals,
    required this._createGoal,
    required this._importGpx,
    DateTime Function() now = DateTime.now,
  }) : super(GoalGateState(today: now())) {
    on<GoalGateStarted>((e, emit) => _search('', emit));
    on<GoalGateQueryChanged>(
      (e, emit) => _search(e.query, emit, failure: () => null),
    );
    on<GoalGateGoalSelected>(
      (e, emit) => emit(state.copyWith(selected: () => e.goal)),
    );
    on<GoalGateContinuePressed>((e, emit) {
      final goal = state.selected;
      if (goal != null) emit(state.copyWith(chosen: () => goal));
    });
    on<GoalGateCreateRequested>(_onCreateRequested);
    on<GoalGateBackToList>(
      (e, emit) => emit(
        state.copyWith(
          view: GoalGateView.search,
          showErrors: false,
          failure: () => null,
        ),
      ),
    );
    on<GoalGateSuggestionChosen>(
      (e, emit) => emit(state.copyWith(chosen: () => e.goal)),
    );
    on<GoalGateNameChanged>((e, emit) => emit(state.copyWith(name: e.name)));
    on<GoalGateDateChanged>(
      (e, emit) => emit(state.copyWith(date: () => e.date)),
    );
    on<GoalGateDistanceChanged>(
      (e, emit) => emit(state.copyWith(distance: e.text)),
    );
    on<GoalGateCityChanged>((e, emit) => emit(state.copyWith(city: e.city)));
    on<GoalGateGpxRequested>(_onGpx);
    on<GoalGateCreateSubmitted>(_onCreate);
  }

  final SearchGoals _searchGoals;
  final FindSimilarGoals _findSimilarGoals;
  final CreateGoal _createGoal;
  final ImportGpx _importGpx;

  /// Cada búsqueda lleva un número: solo vale la respuesta de la última.
  var _searchId = 0;

  Future<void> _search(
    String query,
    Emitter<GoalGateState> emit, {
    Failure? Function()? failure,
  }) async {
    final id = ++_searchId;
    emit(
      state.copyWith(
        query: query,
        status: GoalGateStatus.loading,
        failure: failure,
      ),
    );
    final result = await _searchGoals(query);
    if (id != _searchId) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        status: GoalGateStatus.ready,
        results: value,
        selected: () => value.any((g) => g.id == state.selected?.id)
            ? state.selected
            : null,
      ),
      Err(:final failure) => state.copyWith(
        status: GoalGateStatus.failure,
        failure: () => failure,
      ),
    });
  }

  Future<void> _onCreateRequested(
    GoalGateCreateRequested e,
    Emitter<GoalGateState> emit,
  ) async {
    final name = state.query.trim();
    emit(
      state.copyWith(
        view: GoalGateView.create,
        name: name,
        similar: const [],
        showErrors: false,
        failure: () => null,
      ),
    );
    final result = await _findSimilarGoals(name);
    if (result case Ok(:final value)) emit(state.copyWith(similar: value));
  }

  Future<void> _onGpx(
    GoalGateGpxRequested e,
    Emitter<GoalGateState> emit,
  ) async {
    emit(state.copyWith(gpxFailure: () => null));
    final result = await _importGpx(const NoParams());
    emit(switch (result) {
      Ok(:final value) => state.copyWith(route: () => value.route),
      Err(failure: GoalFailure(type: GoalFailureType.cancelled)) => state,
      Err(:final failure) => state.copyWith(gpxFailure: () => failure),
    });
  }

  Future<void> _onCreate(
    GoalGateCreateSubmitted e,
    Emitter<GoalGateState> emit,
  ) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isCreateValid) return;
    emit(state.copyWith(status: GoalGateStatus.creating, failure: () => null));
    final result = await _createGoal(state.toNewGoal());
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        status: GoalGateStatus.ready,
        chosen: () => value,
      ),
      // 409: vuelve a la lista con el aviso para buscarlo y elegirlo.
      Err(failure: GoalFailure(type: GoalFailureType.alreadyInCatalog)) &&
          Err(:final failure) =>
        state.copyWith(
          status: GoalGateStatus.ready,
          view: GoalGateView.search,
          failure: () => failure,
        ),
      Err(:final failure) => state.copyWith(
        status: GoalGateStatus.ready,
        failure: () => failure,
      ),
    });
  }
}
