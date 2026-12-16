import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/club.dart';
import '../../../domain/entities/club_content.dart';
import '../../../domain/entities/club_failure.dart';
import '../../../domain/usecases/get_club.dart';
import '../../../domain/usecases/pick_club_media.dart';
import '../../../domain/usecases/publish_club_highlight.dart';
import '../../../domain/validators/club_validators.dart';

part 'club_content_form_event.dart';
part 'club_content_form_state.dart';

/// «Nuevo destacado» (CLUB-032), solo administradores. Los errores se ven
/// tras el primer intento. «Crear evento» (CLUB-030) es el formulario de
/// `features/events`.
class ClubContentFormBloc
    extends Bloc<ClubContentFormEvent, ClubContentFormState> {
  ClubContentFormBloc({
    required this._getClub,
    required this._publish,
    required this._pickMedia,
  }) : super(const ClubContentFormState()) {
    on<ClubContentFormStarted>(
      (e, emit) => emit(ClubContentFormState(clubId: e.clubId)),
    );
    on<ClubContentFieldsChanged>(
      (e, emit) => emit(
        state.copyWith(
          fields: e.fields,
          errors: state.showErrors ? _validate(e.fields) : null,
          failure: () => null,
        ),
      ),
    );
    on<ClubContentMediaRequested>((e, emit) async {
      emit(switch (await _pickMedia(state.fields.highlight)) {
        Ok(:final value) => state.copyWith(
          fields: state.fields.copyWith(mediaUrl: value),
        ),
        Err() => state.copyWith(mediaFailedId: state.mediaFailedId + 1),
      });
    });
    on<ClubContentFormSubmitted>(_onSubmitted);
  }

  final GetClub _getClub;
  final PublishClubHighlight _publish;
  final PickClubMedia _pickMedia;

  Map<ClubContentField, ClubFieldError> _validate(ClubContentFields f) {
    final all = {
      ClubContentField.description: ClubValidators.text(f.description),
      ClubContentField.media:
          f.highlight != ClubHighlightKind.text && f.mediaUrl == null
          ? ClubFieldError.mediaMissing
          : null,
    };
    return {
      for (final e in all.entries)
        if (e.value != null) e.key: e.value!,
    };
  }

  Future<Result<void>> _save(Club club) {
    final f = state.fields;
    return _publish(
      PublishClubHighlightParams(
        club,
        ClubHighlightDraft(
          text: f.description.trim(),
          kind: f.highlight,
          pinned: f.pinned,
          mediaUrl: f.mediaUrl,
        ),
      ),
    );
  }

  Future<void> _onSubmitted(
    ClubContentFormSubmitted e,
    Emitter<ClubContentFormState> emit,
  ) async {
    if (state.status != ClubContentFormStatus.editing) return;
    final errors = _validate(state.fields);
    if (errors.isNotEmpty) {
      return emit(state.copyWith(showErrors: true, errors: errors));
    }
    emit(
      state.copyWith(status: ClubContentFormStatus.saving, failure: () => null),
    );
    // El club se pide al guardar: el rol pudo cambiar mientras se escribía.
    final Result<void> r = switch (await _getClub(state.clubId)) {
      Ok(:final value) => await _save(value),
      Err(:final failure) => Err(failure),
    };
    emit(
      r is Err<void>
          ? state.copyWith(
              status: ClubContentFormStatus.editing,
              failure: () => switch (r.failure) {
                final ClubFailure f => f,
                _ => const ClubFailure(ClubFailureType.unknown),
              },
            )
          : state.copyWith(status: ClubContentFormStatus.saved),
    );
  }
}
