import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/onboarding_progress.dart';
import '../../../domain/usecases/clear_onboarding.dart';
import '../../../domain/usecases/load_onboarding.dart';
import '../../../domain/usecases/watch_onboarding.dart';

part 'onboarding_gate_event.dart';
part 'onboarding_gate_state.dart';

/// Estado global del onboarding: decide, junto con la sesión, si la persona
/// va a la pantalla de dispositivo o a Inicio.
class OnboardingGateBloc
    extends Bloc<OnboardingGateEvent, OnboardingGateState> {
  OnboardingGateBloc({
    required this._loadOnboarding,
    required this._clearOnboarding,
    required WatchOnboarding watchOnboarding,
  }) : super(const OnboardingGateState()) {
    on<OnboardingUserChanged>(_onUserChanged);
    on<_OnboardingProgressUpdated>(_onProgressUpdated);
    _subscription = watchOnboarding().listen(
      (p) => add(_OnboardingProgressUpdated(p)),
    );
  }

  final LoadOnboarding _loadOnboarding;
  final ClearOnboarding _clearOnboarding;
  late final StreamSubscription<OnboardingProgress?> _subscription;

  Future<void> _onUserChanged(
    OnboardingUserChanged e,
    Emitter<OnboardingGateState> emit,
  ) async {
    if (e.userId == state.userId) return;
    if (e.userId == null) {
      _clearOnboarding();
      emit(const OnboardingGateState());
      return;
    }
    emit(OnboardingGateState(userId: e.userId));
    final result = await _loadOnboarding(
      OnboardingUser(e.userId!, name: e.name),
    );
    // Si no se pudo cargar, no se bloquea la entrada: va a Inicio.
    if (result is Err<OnboardingProgress>) {
      emit(state.copyWith(stage: OnboardingStage.done));
    }
  }

  void _onProgressUpdated(
    _OnboardingProgressUpdated e,
    Emitter<OnboardingGateState> emit,
  ) {
    final progress = e.progress;
    if (progress == null || state.userId == null) return;
    // Ya abierto, el onboarding no se cierra porque se completen sus pasos
    // (p. ej. al conectar el reloj): solo al terminar o saltar la entrada.
    if (state.stage == OnboardingStage.entryPending &&
        !progress.entryCompleted) {
      return;
    }
    emit(state.copyWith(stage: progress.stage));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
