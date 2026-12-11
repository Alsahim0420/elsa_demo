import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/profile.dart';
import '../../../domain/services/units.dart';
import '../../../domain/usecases/get_profile.dart';
import '../../../domain/usecases/update_body_metrics.dart';
import '../../../domain/validators/profile_validators.dart';
import '../profile_form_status.dart';

part 'nutrition_event.dart';
part 'nutrition_state.dart';

/// Nutrición (PER-016): peso actual y objetivo, altura, tipo corporal y
/// dieta. El peso y la altura son los mismos del onboarding y del plan.
class NutritionBloc extends Bloc<NutritionEvent, NutritionState> {
  NutritionBloc({required this._getProfile, required this._update})
    : super(const NutritionState()) {
    on<NutritionStarted>(_onStarted);
    on<NutritionEdited>((e, emit) => emit(state.copyWith(form: e.form)));
    on<NutritionSubmitted>(_onSubmitted);
  }

  final GetProfile _getProfile;
  final UpdateBodyMetrics _update;

  Future<void> _onStarted(
    NutritionStarted e,
    Emitter<NutritionState> emit,
  ) async {
    emit(state.copyWith(status: ProfileFormStatus.loading));
    switch (await _getProfile(const NoParams())) {
      case Ok(:final value):
        final form = NutritionForm.of(value.body);
        emit(
          state.copyWith(
            status: ProfileFormStatus.ready,
            initial: form,
            form: form,
          ),
        );
      case Err():
        emit(state.copyWith(status: ProfileFormStatus.loadFailed));
    }
  }

  Future<void> _onSubmitted(
    NutritionSubmitted e,
    Emitter<NutritionState> emit,
  ) async {
    if (state.isSaving || state.status == ProfileFormStatus.loading) return;
    if (!state.isValid) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: ProfileFormStatus.saving));
    final form = state.form;
    switch (await _update(form.toEntity())) {
      case Ok():
        final planChanges =
            form.weight != state.initial.weight ||
            form.height != state.initial.height;
        emit(
          state.copyWith(
            status: ProfileFormStatus.saved,
            initial: form,
            outcome: planChanges
                ? ProfileSaveOutcome.planMayChange
                : ProfileSaveOutcome.saved,
          ),
        );
      case Err():
        emit(
          state.copyWith(
            status: ProfileFormStatus.ready,
            saveFailedId: state.saveFailedId + 1,
          ),
        );
    }
  }
}
