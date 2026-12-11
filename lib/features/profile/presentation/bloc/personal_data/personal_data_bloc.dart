import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/profile.dart';
import '../../../domain/entities/profile_failure.dart';
import '../../../domain/usecases/change_profile_photo.dart';
import '../../../domain/usecases/get_profile.dart';
import '../../../domain/usecases/update_personal_data.dart';
import '../../../domain/validators/profile_validators.dart';
import '../profile_form_status.dart';

part 'personal_data_event.dart';
part 'personal_data_state.dart';

/// Datos personales (PER-007): formulario con errores derivados de los
/// validadores y la foto (subiendo, con error o «Muy pronto»).
class PersonalDataBloc extends Bloc<PersonalDataEvent, PersonalDataState> {
  PersonalDataBloc({
    required this._getProfile,
    required this._update,
    required this._changePhoto,
    DateTime Function()? now,
  }) : super(PersonalDataState(today: (now ?? DateTime.now)())) {
    on<PersonalDataStarted>(_onStarted);
    on<PersonalDataEdited>((e, emit) => emit(state.copyWith(form: e.form)));
    on<PersonalDataSubmitted>(_onSubmitted);
    on<PersonalDataPhotoRequested>(_onPhoto);
  }

  final GetProfile _getProfile;
  final UpdatePersonalData _update;
  final ChangeProfilePhoto _changePhoto;

  Future<void> _onStarted(
    PersonalDataStarted e,
    Emitter<PersonalDataState> emit,
  ) async {
    emit(state.copyWith(status: ProfileFormStatus.loading));
    switch (await _getProfile(const NoParams())) {
      case Ok(:final value):
        final form = PersonalForm.of(value.personal);
        emit(
          state.copyWith(
            status: ProfileFormStatus.ready,
            base: value.personal,
            initial: form,
            form: form,
            photoUrl: () => value.photoUrl,
          ),
        );
      case Err():
        emit(state.copyWith(status: ProfileFormStatus.loadFailed));
    }
  }

  Future<void> _onSubmitted(
    PersonalDataSubmitted e,
    Emitter<PersonalDataState> emit,
  ) async {
    final base = state.base;
    if (base == null || state.isSaving) return;
    if (!state.isValid) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: ProfileFormStatus.saving));
    final form = state.form;
    switch (await _update(form.apply(base))) {
      case Ok():
        emit(
          state.copyWith(
            status: ProfileFormStatus.saved,
            initial: form,
            outcome: form.affectsPlan(state.initial)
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

  Future<void> _onPhoto(
    PersonalDataPhotoRequested e,
    Emitter<PersonalDataState> emit,
  ) async {
    if (state.photoStatus == PhotoStatus.uploading) return;
    emit(state.copyWith(photoStatus: PhotoStatus.uploading));
    switch (await _changePhoto(const NoParams())) {
      case Ok(:final value):
        emit(
          state.copyWith(photoStatus: PhotoStatus.idle, photoUrl: () => value),
        );
      case Err(
        failure: ProfileFailure(type: ProfileFailureType.photoUnsupported),
      ):
        emit(state.copyWith(photoStatus: PhotoStatus.unsupported));
      case Err(
        failure: ProfileFailure(type: ProfileFailureType.photoUnavailable),
      ):
        emit(
          state.copyWith(
            photoStatus: PhotoStatus.idle,
            photoSoonId: state.photoSoonId + 1,
          ),
        );
      case Err(failure: ProfileFailure(type: ProfileFailureType.cancelled)):
        emit(state.copyWith(photoStatus: PhotoStatus.idle));
      case Err():
        emit(
          state.copyWith(
            photoStatus: PhotoStatus.idle,
            saveFailedId: state.saveFailedId + 1,
          ),
        );
    }
  }
}
