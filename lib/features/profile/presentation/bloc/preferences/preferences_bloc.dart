import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/profile.dart';
import '../../../domain/usecases/get_profile.dart';
import '../../../domain/usecases/update_preferences.dart';
import '../profile_form_status.dart';

part 'preferences_event.dart';
part 'preferences_state.dart';

/// Preferencias (PER-014): unidades de distancia y notificaciones.
class PreferencesBloc extends Bloc<PreferencesEvent, PreferencesState> {
  PreferencesBloc({required this._getProfile, required this._update})
    : super(const PreferencesState()) {
    on<PreferencesStarted>(_onStarted);
    on<PreferencesUnitChanged>(
      (e, emit) =>
          emit(state.copyWith(form: state.form.copyWith(distanceUnit: e.unit))),
    );
    on<PreferencesNotificationsChanged>(
      (e, emit) => emit(
        state.copyWith(form: state.form.copyWith(notifications: e.value)),
      ),
    );
    on<PreferencesSubmitted>(_onSubmitted);
  }

  final GetProfile _getProfile;
  final UpdatePreferences _update;

  Future<void> _onStarted(
    PreferencesStarted e,
    Emitter<PreferencesState> emit,
  ) async {
    emit(state.copyWith(status: ProfileFormStatus.loading));
    switch (await _getProfile(const NoParams())) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: ProfileFormStatus.ready,
            initial: value.preferences,
            form: value.preferences,
          ),
        );
      case Err():
        emit(state.copyWith(status: ProfileFormStatus.loadFailed));
    }
  }

  Future<void> _onSubmitted(
    PreferencesSubmitted e,
    Emitter<PreferencesState> emit,
  ) async {
    if (state.status != ProfileFormStatus.ready) return;
    emit(state.copyWith(status: ProfileFormStatus.saving));
    final form = state.form;
    switch (await _update(form)) {
      case Ok():
        emit(state.copyWith(status: ProfileFormStatus.saved, initial: form));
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
