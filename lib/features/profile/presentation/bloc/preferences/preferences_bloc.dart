import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/profile.dart';
import '../../../domain/usecases/get_profile.dart';
import '../../../domain/usecases/update_preferences.dart';
import '../../../../notifications/domain/validators/quiet_hours_validator.dart';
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
    on<PreferencesQuietTimeChanged>(
      (e, emit) => emit(
        state.copyWith(
          quietStart: e.start,
          quietEnd: e.end,
          quietStartError: e.start == null ? null : () => null,
          quietEndError: e.end == null ? null : () => null,
        ),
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
            quietStart: QuietHoursValidator.format(
              value.preferences.notifications.quietHours.start,
            ),
            quietEnd: QuietHoursValidator.format(
              value.preferences.notifications.quietHours.end,
            ),
          ),
        );
      case Err():
        emit(state.copyWith(status: ProfileFormStatus.loadFailed));
    }
  }

  /// El formulario con el horario de silencio escrito; `null` (y los
  /// errores en los campos) si no es válido. Apagado no se valida.
  ProfilePreferences? _withQuietHours(Emitter<PreferencesState> emit) {
    final n = state.form.notifications;
    final start = QuietHoursValidator.parse(state.quietStart);
    final end = QuietHoursValidator.parse(state.quietEnd);
    if (!n.quietHours.enabled) {
      return state.form.copyWith(
        notifications: n.copyWith(
          quietHours: n.quietHours.copyWith(start: start, end: end),
        ),
      );
    }
    if (start == null || end == null) {
      emit(
        state.copyWith(
          quietStartError: () =>
              start == null ? QuietHoursError.invalidTime : null,
          quietEndError: () => end == null ? QuietHoursError.invalidTime : null,
        ),
      );
      return null;
    }
    final quiet = n.quietHours.copyWith(start: start, end: end);
    final error = QuietHoursValidator.validate(quiet);
    if (error != null) {
      emit(state.copyWith(quietEndError: () => error));
      return null;
    }
    return state.form.copyWith(notifications: n.copyWith(quietHours: quiet));
  }

  Future<void> _onSubmitted(
    PreferencesSubmitted e,
    Emitter<PreferencesState> emit,
  ) async {
    if (state.status != ProfileFormStatus.ready) return;
    final form = _withQuietHours(emit);
    if (form == null) return;
    emit(state.copyWith(status: ProfileFormStatus.saving));
    switch (await _update(form)) {
      case Ok():
        final quiet = form.notifications.quietHours;
        emit(
          state.copyWith(
            status: ProfileFormStatus.saved,
            initial: form,
            form: form,
            quietStart: QuietHoursValidator.format(quiet.start),
            quietEnd: QuietHoursValidator.format(quiet.end),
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
