import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../goals/domain/entities/session.dart';
import '../../../../goals/domain/usecases/watch_session_changes.dart';
import '../../../domain/entities/performance.dart';
import '../../../domain/entities/training_overview.dart';
import '../../../domain/entities/week_volume.dart';
import '../../../domain/usecases/get_performance_trend.dart';
import '../../../domain/usecases/get_week_analysis.dart';
import '../training_status.dart';

export '../training_status.dart';

part 'training_week_event.dart';
part 'training_week_state.dart';

/// Entreno · Semana (ENT-011…016): volumen, balance de cargas, zonas y
/// gestión del rendimiento. Se puede ir hasta [weeksBack] semanas atrás.
class TrainingWeekBloc extends Bloc<TrainingWeekEvent, TrainingWeekState> {
  TrainingWeekBloc({
    required this._getWeekAnalysis,
    required this._getPerformanceTrend,
    required WatchSessionChanges watchSessionChanges,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const TrainingWeekState()) {
    on<TrainingWeekStarted>(_onStarted);
    on<TrainingWeekRetried>(_onStarted);
    on<TrainingWeekShifted>(_onShifted);
    on<TrainingCurrentWeekRequested>(_onCurrent);
    on<TrainingVolumeMetricChanged>(
      (e, emit) => emit(state.copyWith(metric: e.metric)),
    );
    on<TrainingZonesSourceChanged>(
      (e, emit) => emit(state.copyWith(zonesSource: e.source)),
    );
    on<TrainingTrendRangeChanged>(_onRangeChanged);
    on<_WeekSessionsChanged>((e, emit) => _loadWeek(emit, quiet: true));
    _changes = watchSessionChanges().listen(
      (s) => add(_WeekSessionsChanged(s)),
    );
  }

  final GetWeekAnalysis _getWeekAnalysis;
  final GetPerformanceTrend _getPerformanceTrend;
  final DateTime Function() _now;
  late final StreamSubscription<PlannedSession> _changes;

  static const weeksBack = 4;

  DateTime get _thisWeek => weekStartOf(_now());

  Future<void> _onStarted(
    TrainingWeekEvent e,
    Emitter<TrainingWeekState> emit,
  ) async {
    emit(
      state.copyWith(
        status: TrainingStatus.loading,
        weekStart: () => state.weekStart ?? _thisWeek,
        thisWeek: () => _thisWeek,
        trendStatus: TrainingStatus.loading,
      ),
    );
    await Future.wait([_loadWeek(emit, quiet: false), _loadTrend(emit)]);
  }

  Future<void> _onShifted(
    TrainingWeekShifted e,
    Emitter<TrainingWeekState> emit,
  ) async {
    final offset = state.weekOffset + e.weeks;
    if (offset < -weeksBack || state.weekStart == null) return;
    final w = state.weekStart!;
    emit(
      state.copyWith(
        status: TrainingStatus.loading,
        weekStart: () => DateTime(w.year, w.month, w.day + 7 * e.weeks),
      ),
    );
    await _loadWeek(emit, quiet: false);
  }

  Future<void> _onCurrent(
    TrainingCurrentWeekRequested e,
    Emitter<TrainingWeekState> emit,
  ) async {
    if (state.weekOffset == 0 && state.status == TrainingStatus.ready) return;
    emit(
      state.copyWith(
        status: TrainingStatus.loading,
        weekStart: () => _thisWeek,
      ),
    );
    await _loadWeek(emit, quiet: false);
  }

  Future<void> _onRangeChanged(
    TrainingTrendRangeChanged e,
    Emitter<TrainingWeekState> emit,
  ) async {
    if (e.range == state.range) return;
    emit(state.copyWith(range: e.range, trendStatus: TrainingStatus.loading));
    await _loadTrend(emit);
  }

  Future<void> _loadWeek(
    Emitter<TrainingWeekState> emit, {
    required bool quiet,
  }) async {
    final week = state.weekStart;
    if (week == null) return;
    final r = await _getWeekAnalysis(WeekQuery(weekStart: week, today: _now()));
    if (isClosed || state.weekStart != week) return;
    switch (r) {
      case Ok(:final value):
        emit(
          state.copyWith(status: TrainingStatus.ready, analysis: () => value),
        );
      case Err():
        if (!quiet || state.analysis == null) {
          emit(state.copyWith(status: TrainingStatus.failure));
        }
    }
  }

  Future<void> _loadTrend(Emitter<TrainingWeekState> emit) async {
    final range = state.range;
    final r = await _getPerformanceTrend(
      TrendQuery(range: range, today: _now()),
    );
    if (isClosed || state.range != range) return;
    emit(switch (r) {
      Ok(:final value) => state.copyWith(
        trendStatus: TrainingStatus.ready,
        trend: value,
      ),
      Err() => state.copyWith(trendStatus: TrainingStatus.failure),
    });
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
