import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../goals/domain/entities/session.dart';
import '../../../../goals/domain/usecases/watch_session_changes.dart';
import '../../../domain/entities/load_week.dart';
import '../../../domain/entities/recovery.dart';
import '../../../domain/entities/training_overview.dart';
import '../../../domain/usecases/get_load_calendar.dart';
import '../../../domain/usecases/get_today_overview.dart';
import '../../../domain/usecases/save_recovery_metrics.dart';
import '../../../domain/validators/recovery_validators.dart';
import '../training_status.dart';

export '../training_status.dart';

part 'training_today_event.dart';
part 'training_today_state.dart';

/// Entreno · Hoy (ENT-006…010): carrusel (rendimiento, coach y
/// recuperación), plan de hoy y calendario de carga. Cuando una sesión
/// cambia (hecha, omitida, movida) vuelve a cargar sin esqueletos.
class TrainingTodayBloc extends Bloc<TrainingTodayEvent, TrainingTodayState> {
  TrainingTodayBloc({
    required this._getTodayOverview,
    required this._getLoadCalendar,
    required this._saveRecoveryMetrics,
    required WatchSessionChanges watchSessionChanges,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const TrainingTodayState()) {
    on<TrainingTodayStarted>(_onStarted);
    on<TrainingTodayRetried>(_onStarted);
    on<_TodaySessionsChanged>(_onSessionsChanged);
    on<TrainingCarouselPageChanged>(
      (e, emit) => emit(state.copyWith(carouselPage: e.page)),
    );
    on<TrainingLoadWeekToggled>(_onWeekToggled);
    on<TrainingRecoveryFieldChanged>(_onFieldChanged);
    on<TrainingRecoverySubmitted>(_onRecoverySubmitted);
    on<TrainingRecoveryDismissed>(
      (e, emit) => emit(state.copyWith(recoveryDismissed: true)),
    );
    _changes = watchSessionChanges().listen(
      (s) => add(_TodaySessionsChanged(s)),
    );
  }

  final GetTodayOverview _getTodayOverview;
  final GetLoadCalendar _getLoadCalendar;
  final SaveRecoveryMetrics _saveRecoveryMetrics;
  final DateTime Function() _now;
  late final StreamSubscription<PlannedSession> _changes;

  Future<void> _onStarted(
    TrainingTodayEvent e,
    Emitter<TrainingTodayState> emit,
  ) async {
    emit(state.copyWith(status: TrainingStatus.loading));
    await _load(emit, quiet: false);
  }

  Future<void> _onSessionsChanged(
    _TodaySessionsChanged e,
    Emitter<TrainingTodayState> emit,
  ) => _load(emit, quiet: true);

  /// Con [quiet] (cambio de una sesión) un fallo conserva lo que se veía.
  Future<void> _load(
    Emitter<TrainingTodayState> emit, {
    required bool quiet,
  }) async {
    final today = _now();
    final (overview, calendar) = await (
      _getTodayOverview(today),
      _getLoadCalendar(today),
    ).wait;
    switch ((overview, calendar)) {
      case (Ok(value: final o), Ok(value: final c)):
        emit(
          state.copyWith(
            status: TrainingStatus.ready,
            overview: () => o,
            loadWeeks: c,
          ),
        );
      default:
        if (!quiet || state.overview == null) {
          emit(state.copyWith(status: TrainingStatus.failure));
        }
    }
  }

  void _onWeekToggled(
    TrainingLoadWeekToggled e,
    Emitter<TrainingTodayState> emit,
  ) {
    final open = state.expandedWeek == e.weekStart;
    emit(state.copyWith(expandedWeek: () => open ? null : e.weekStart));
  }

  void _onFieldChanged(
    TrainingRecoveryFieldChanged e,
    Emitter<TrainingTodayState> emit,
  ) {
    emit(switch (e.field) {
      RecoveryField.sleep => state.copyWith(sleep: e.value),
      RecoveryField.restingHr => state.copyWith(restingHr: e.value),
      RecoveryField.hrv => state.copyWith(hrv: e.value),
    });
  }

  Future<void> _onRecoverySubmitted(
    TrainingRecoverySubmitted e,
    Emitter<TrainingTodayState> emit,
  ) async {
    if (state.saving) return;
    emit(state.copyWith(showErrors: true, notice: () => null));
    if (!state.recoveryValid) return;
    emit(state.copyWith(saving: true));
    final r = await _saveRecoveryMetrics(
      RecoveryEntry(
        sleepHours: RecoveryValidators.parseHours(state.sleep)!,
        restingHr: RecoveryValidators.parseInt(state.restingHr)!,
        hrv: RecoveryValidators.parseInt(state.hrv)!,
      ),
    );
    final overview = state.overview;
    emit(switch (r) {
      Ok(:final value) when overview != null => state.copyWith(
        saving: false,
        showErrors: false,
        notice: () => TodayNotice.recoverySaved,
        overview: () => TodayOverview(
          hasPlan: overview.hasPlan,
          performance: overview.performance,
          previousPerformance: overview.previousPerformance,
          coachMessage: overview.coachMessage,
          recovery: value,
          todaySession: overview.todaySession,
        ),
      ),
      Ok() => state.copyWith(saving: false),
      Err() => state.copyWith(
        saving: false,
        notice: () => TodayNotice.saveFailed,
      ),
    });
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
