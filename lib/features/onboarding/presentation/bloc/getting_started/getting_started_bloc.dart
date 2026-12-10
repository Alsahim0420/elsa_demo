import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/getting_started.dart';
import '../../../domain/entities/onboarding_progress.dart';
import '../../../domain/usecases/update_getting_started.dart';
import '../../../domain/usecases/watch_onboarding.dart';

part 'getting_started_event.dart';
part 'getting_started_state.dart';

/// Tarjeta «Primeros pasos» de Inicio y su entrada en Mi Perfil.
///
/// La primera vez aparece desplegada; después, plegada. Si se cierra, se
/// retoma desde Mi Perfil.
class GettingStartedBloc
    extends Bloc<GettingStartedEvent, GettingStartedState> {
  GettingStartedBloc({
    required this._updateGettingStarted,
    required this._watchOnboarding,
  }) : super(const GettingStartedState()) {
    on<GettingStartedStarted>(_onStarted);
    on<GettingStartedToggled>(
      (e, emit) => emit(state.copyWith(expanded: !state.expanded)),
    );
    on<GettingStartedHidden>(_onHidden);
    on<GettingStartedReopened>(_onReopened);
    on<_GettingStartedProgressChanged>(_onProgress);
  }

  final UpdateGettingStarted _updateGettingStarted;
  final WatchOnboarding _watchOnboarding;
  StreamSubscription<OnboardingProgress?>? _subscription;

  Future<void> _onStarted(
    GettingStartedStarted e,
    Emitter<GettingStartedState> emit,
  ) async {
    _subscription ??= _watchOnboarding().listen(
      (p) => add(_GettingStartedProgressChanged(p)),
    );
    final progress = _watchOnboarding.current;
    if (progress == null) return;
    final prefs = progress.gettingStarted;
    emit(
      GettingStartedState(
        ready: true,
        completed: progress.completedSteps,
        expanded: !prefs.seen,
        hidden: prefs.hidden,
      ),
    );
    if (!prefs.seen) {
      await _updateGettingStarted(prefs.copyWith(seen: true));
    }
  }

  void _onProgress(
    _GettingStartedProgressChanged e,
    Emitter<GettingStartedState> emit,
  ) {
    final progress = e.progress;
    if (progress == null) return;
    emit(
      state.copyWith(
        ready: true,
        completed: progress.completedSteps,
        hidden: progress.gettingStarted.hidden,
      ),
    );
  }

  Future<void> _onHidden(
    GettingStartedHidden e,
    Emitter<GettingStartedState> emit,
  ) async {
    emit(state.copyWith(hidden: true));
    await _savePrefs(hidden: true);
  }

  Future<void> _onReopened(
    GettingStartedReopened e,
    Emitter<GettingStartedState> emit,
  ) async {
    emit(state.copyWith(hidden: false, expanded: false));
    await _savePrefs(hidden: false);
  }

  /// Si guardar falla, la tarjeta queda como la dejó la persona en esta
  /// sesión y se vuelve a intentar la próxima vez.
  Future<void> _savePrefs({required bool hidden}) async {
    final prefs =
        _watchOnboarding.current?.gettingStarted ?? const GettingStartedPrefs();
    await _updateGettingStarted(prefs.copyWith(seen: true, hidden: hidden));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
