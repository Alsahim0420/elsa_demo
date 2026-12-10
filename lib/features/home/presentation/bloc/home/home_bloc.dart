import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../goals/domain/entities/session.dart';
import '../../../../goals/domain/usecases/start_premium.dart';
import '../../../../goals/domain/usecases/watch_session_changes.dart';
import '../../../domain/entities/home_header.dart';
import '../../../domain/entities/home_highlights.dart';
import '../../../domain/entities/training_snapshot.dart';
import '../../../domain/usecases/get_home_header.dart';
import '../../../domain/usecases/get_home_highlights.dart';
import '../../../domain/usecases/get_training_snapshot.dart';

part 'home_event.dart';
part 'home_state.dart';

/// Inicio (INI-002): barra superior, entreno (cuenta regresiva y hoy) y
/// destacados (evento y coach). Cada parte carga por su lado: si una falla,
/// las demás se ven igual. Si la carga pasa de [slowAfter], marca la demora
/// («¿Problemas al cargar? Desliza para refrescar.»).
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required this._getHomeHeader,
    required this._getTrainingSnapshot,
    required this._getHomeHighlights,
    required this._startPremium,
    required WatchSessionChanges watchSessionChanges,
    this.slowAfter = const Duration(seconds: 6),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefreshed>(_onRefreshed);
    on<HomeSlowLoadDetected>(_onSlow);
    on<HomePremiumRequested>(_onPremium);
    on<_HomeSessionsChanged>(_onSessionsChanged);
    _changes = watchSessionChanges().listen(
      (s) => add(_HomeSessionsChanged(s)),
    );
  }

  final GetHomeHeader _getHomeHeader;
  final GetTrainingSnapshot _getTrainingSnapshot;
  final GetHomeHighlights _getHomeHighlights;
  final StartPremium _startPremium;

  /// Cero desactiva la demora.
  final Duration slowAfter;
  final DateTime Function() _now;
  Timer? _slowTimer;
  late final StreamSubscription<PlannedSession> _changes;

  Future<void> _onStarted(HomeStarted e, Emitter<HomeState> emit) async {
    _watchSlowLoad();
    await _load(emit);
  }

  Future<void> _onRefreshed(HomeRefreshed e, Emitter<HomeState> emit) async {
    if (state.refreshing) return;
    HomeSectionStatus retry(HomeSectionStatus s) =>
        s == HomeSectionStatus.failure ? HomeSectionStatus.loading : s;
    emit(
      state.copyWith(
        refreshing: true,
        slow: false,
        headerStatus: retry(state.headerStatus),
        trainingStatus: retry(state.trainingStatus),
        highlightsStatus: retry(state.highlightsStatus),
      ),
    );
    _watchSlowLoad();
    await _load(emit);
    emit(state.copyWith(refreshing: false));
  }

  void _onSlow(HomeSlowLoadDetected e, Emitter<HomeState> emit) {
    if (state.anyLoading) emit(state.copyWith(slow: true));
  }

  /// «Quiero ser Premium» (simulado: se activa al instante) y vuelve a
  /// cargar la barra superior.
  Future<void> _onPremium(
    HomePremiumRequested e,
    Emitter<HomeState> emit,
  ) async {
    if (await _startPremium(const NoParams()) case Err()) return;
    final r = await _getHomeHeader(const NoParams());
    if (r case Ok(:final value)) {
      emit(
        state.copyWith(
          headerStatus: HomeSectionStatus.ready,
          header: () => value,
        ),
      );
    }
  }

  /// Una sesión cambió en Entreno o en su detalle: recarga la tarjeta de
  /// hoy sin esqueletos (si falla, conserva lo que se veía).
  Future<void> _onSessionsChanged(
    _HomeSessionsChanged e,
    Emitter<HomeState> emit,
  ) async {
    final now = _now();
    final r = await _getTrainingSnapshot(
      DateTime(now.year, now.month, now.day),
    );
    if (r case Ok(:final value)) {
      emit(
        state.copyWith(
          trainingStatus: HomeSectionStatus.ready,
          training: () => value,
        ),
      );
    }
  }

  void _watchSlowLoad() {
    _slowTimer?.cancel();
    if (slowAfter <= Duration.zero) return;
    _slowTimer = Timer(slowAfter, () {
      if (!isClosed) add(const HomeSlowLoadDetected());
    });
  }

  /// Carga las tres partes a la vez. Al refrescar, una parte que falla
  /// conserva lo que ya mostraba.
  Future<void> _load(Emitter<HomeState> emit) async {
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    HomeSectionStatus failed(Object? previous) =>
        previous == null ? HomeSectionStatus.failure : HomeSectionStatus.ready;

    await Future.wait([
      _getHomeHeader(const NoParams()).then((r) {
        if (isClosed) return;
        emit(switch (r) {
          Ok(:final value) => state.copyWith(
            headerStatus: HomeSectionStatus.ready,
            header: () => value,
          ),
          Err() => state.copyWith(headerStatus: failed(state.header)),
        });
      }),
      _getTrainingSnapshot(today).then((r) {
        if (isClosed) return;
        emit(switch (r) {
          Ok(:final value) => state.copyWith(
            trainingStatus: HomeSectionStatus.ready,
            training: () => value,
          ),
          Err() => state.copyWith(trainingStatus: failed(state.training)),
        });
      }),
      _getHomeHighlights(const NoParams()).then((r) {
        if (isClosed) return;
        emit(switch (r) {
          Ok(:final value) => state.copyWith(
            highlightsStatus: HomeSectionStatus.ready,
            highlights: () => value,
          ),
          Err() => state.copyWith(highlightsStatus: failed(state.highlights)),
        });
      }),
    ]);
    _slowTimer?.cancel();
    if (!isClosed && state.slow) emit(state.copyWith(slow: false));
  }

  @override
  Future<void> close() async {
    _slowTimer?.cancel();
    await _changes.cancel();
    return super.close();
  }
}
