import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/getting_started.dart';
import '../../../domain/entities/onboarding_progress.dart';
import '../../../domain/usecases/complete_entry.dart';
import '../../../domain/usecases/watch_onboarding.dart';

part 'onboarding_flow_event.dart';
part 'onboarding_flow_state.dart';

/// Páginas de primeros pasos al abrir la app: qué pasos se muestran (los
/// pendientes al abrir, en orden), en cuál está la persona y el cierre.
///
/// Los pasos se fijan al abrir: completar uno no lo quita mientras se ve
/// (se puede volver a él). Al pasar del último, [CompleteEntry] cierra las
/// páginas en esta apertura y la redirección lleva a Inicio.
class OnboardingFlowBloc
    extends Bloc<OnboardingFlowEvent, OnboardingFlowState> {
  OnboardingFlowBloc({
    required this._completeEntry,
    required WatchOnboarding watchOnboarding,
  }) : super(
         OnboardingFlowState.from(
           watchOnboarding.current ?? const OnboardingProgress(),
         ),
       ) {
    on<OnboardingFlowNextPressed>(_onNext);
    on<OnboardingFlowBackPressed>(_onBack);
  }

  final CompleteEntry _completeEntry;

  Future<void> _onNext(
    OnboardingFlowNextPressed e,
    Emitter<OnboardingFlowState> emit,
  ) async {
    if (state.isBusy || state.status == OnboardingFlowStatus.finished) return;
    if (!state.isLast) {
      emit(state.copyWith(index: state.index + 1, failure: () => null));
      return;
    }
    emit(
      state.copyWith(
        status: OnboardingFlowStatus.finishing,
        failure: () => null,
      ),
    );
    final result = await _completeEntry(const NoParams());
    emit(switch (result) {
      Ok() => state.copyWith(status: OnboardingFlowStatus.finished),
      Err(:final failure) => state.copyWith(
        status: OnboardingFlowStatus.active,
        failure: () => failure,
      ),
    });
  }

  void _onBack(OnboardingFlowBackPressed e, Emitter<OnboardingFlowState> emit) {
    if (state.isFirst || state.isBusy) return;
    emit(state.copyWith(index: state.index - 1, failure: () => null));
  }
}
