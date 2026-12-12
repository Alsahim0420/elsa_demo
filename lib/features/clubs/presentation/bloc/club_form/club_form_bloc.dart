import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/club.dart';
import '../../../domain/entities/club_failure.dart';
import '../../../domain/usecases/create_club.dart';
import '../../../domain/usecases/get_club.dart';
import '../../../domain/usecases/pick_club_logo.dart';
import '../../../domain/usecases/update_club.dart';
import '../../../domain/validators/club_validators.dart';

part 'club_form_event.dart';
part 'club_form_state.dart';

/// Crear o editar un club (propuesto). Los errores salen de los validadores
/// y se ven tras el primer intento, como en los formularios de acceso.
class ClubFormBloc extends Bloc<ClubFormEvent, ClubFormState> {
  ClubFormBloc({
    required this._getClub,
    required this._create,
    required this._update,
    required this._pickLogo,
  }) : super(const ClubFormState()) {
    on<ClubFormStarted>(_onStarted);
    on<ClubFormChanged>(
      (e, emit) => emit(state.copyWith(draft: e.draft, failure: () => null)),
    );
    on<ClubFormLogoRequested>((e, emit) async {
      emit(switch (await _pickLogo(const NoParams())) {
        Ok(:final value) => state.copyWith(
          draft: state.draft.copyWith(logoUrl: value),
        ),
        Err() => state.copyWith(logoFailedId: state.logoFailedId + 1),
      });
    });
    on<ClubFormSubmitted>(_onSubmitted);
  }

  final GetClub _getClub;
  final CreateClub _create;
  final UpdateClub _update;
  final PickClubLogo _pickLogo;

  Future<void> _onStarted(
    ClubFormStarted e,
    Emitter<ClubFormState> emit,
  ) async {
    final id = e.clubId;
    if (id == null) {
      return emit(state.copyWith(status: ClubFormStatus.editing));
    }
    emit(state.copyWith(clubId: id, status: ClubFormStatus.loading));
    emit(switch (await _getClub(id)) {
      Ok(:final value) => state.copyWith(
        status: ClubFormStatus.editing,
        club: value,
        draft: ClubDraft.of(value),
      ),
      Err() => state.copyWith(status: ClubFormStatus.loadFailed),
    });
  }

  Future<void> _onSubmitted(
    ClubFormSubmitted e,
    Emitter<ClubFormState> emit,
  ) async {
    if (state.status != ClubFormStatus.editing) return;
    if (!state.isValid) return emit(state.copyWith(showErrors: true));
    emit(state.copyWith(status: ClubFormStatus.saving, failure: () => null));
    final club = state.club;
    final r = club == null
        ? await _create(state.draft)
        : await _update(UpdateClubParams(club, state.draft));
    emit(switch (r) {
      Ok(:final value) => state.copyWith(
        status: ClubFormStatus.saved,
        club: value,
      ),
      Err(:final failure) => state.copyWith(
        status: ClubFormStatus.editing,
        failure: () => failure is ClubFailure
            ? failure
            : const ClubFailure(ClubFailureType.unknown),
      ),
    });
  }
}
