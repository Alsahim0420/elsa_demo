import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/profile.dart';
import '../../../domain/usecases/get_profile.dart';
import '../../../domain/usecases/update_privacy.dart';
import '../profile_form_status.dart';

part 'privacy_event.dart';
part 'privacy_state.dart';

/// Privacidad (PER-015). Si la persona es menor de edad, el perfil queda
/// solo para seguidores y no se puede cambiar.
class PrivacyBloc extends Bloc<PrivacyEvent, PrivacyState> {
  PrivacyBloc({
    required this._getProfile,
    required this._update,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const PrivacyState()) {
    on<PrivacyStarted>(_onStarted);
    on<PrivacyProfileChanged>((e, emit) {
      if (state.isMinor) return;
      emit(state.copyWith(form: state.form.copyWith(profile: e.value)));
    });
    on<PrivacyActivitiesChanged>(
      (e, emit) =>
          emit(state.copyWith(form: state.form.copyWith(activities: e.value))),
    );
    on<PrivacySubmitted>(_onSubmitted);
  }

  final GetProfile _getProfile;
  final UpdatePrivacy _update;
  final DateTime Function() _now;

  Future<void> _onStarted(PrivacyStarted e, Emitter<PrivacyState> emit) async {
    emit(state.copyWith(status: ProfileFormStatus.loading));
    switch (await _getProfile(const NoParams())) {
      case Ok(:final value):
        final minor = value.isMinor(_now());
        final form = minor
            ? value.privacy.copyWith(profile: ProfileVisibility.followers)
            : value.privacy;
        emit(
          state.copyWith(
            status: ProfileFormStatus.ready,
            isMinor: minor,
            initial: form,
            form: form,
          ),
        );
      case Err():
        emit(state.copyWith(status: ProfileFormStatus.loadFailed));
    }
  }

  Future<void> _onSubmitted(
    PrivacySubmitted e,
    Emitter<PrivacyState> emit,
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
