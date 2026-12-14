import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/challenge.dart';
import '../../../domain/entities/challenge_failure.dart';
import '../../../domain/services/challenge_permissions.dart';
import '../../../domain/usecases/save_challenge.dart';
import '../../../domain/validators/challenge_validators.dart';

part 'challenge_form_event.dart';
part 'challenge_form_state.dart';

/// Crear o editar un reto de un club (CLUB-031). Los errores se ven tras el
/// primer intento.
class ChallengeFormBloc extends Bloc<ChallengeFormEvent, ChallengeFormState> {
  ChallengeFormBloc({required this._save, DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const ChallengeFormState()) {
    on<ChallengeFormStarted>((e, emit) {
      final editing = e.editing;
      final fields = editing == null
          ? const ChallengeFields()
          : ChallengeFields.of(editing);
      emit(
        ChallengeFormState(
          clubId: e.clubId,
          editing: editing,
          locked:
              editing != null &&
              !ChallengePermissions.canEditGoal(editing, _now()),
          initial: fields,
          fields: fields,
        ),
      );
    });
    on<ChallengeFieldsChanged>(
      (e, emit) => emit(
        state.copyWith(
          fields: e.fields,
          errors: state.showErrors ? _validate(e.fields) : null,
          failure: () => null,
        ),
      ),
    );
    on<ChallengeFormSubmitted>(_onSubmitted);
  }

  final SaveChallenge _save;
  final DateTime Function() _now;

  Map<ChallengeField, ChallengeFieldError> _validate(ChallengeFields f) => {
    ChallengeField.description: ?ChallengeValidators.description(f.description),
    ChallengeField.range: ?ChallengeValidators.range(
      f.range,
      _now(),
      editing: state.editing,
    ),
    ChallengeField.goal: ?ChallengeValidators.goal(f.goal),
  };

  Future<void> _onSubmitted(
    ChallengeFormSubmitted e,
    Emitter<ChallengeFormState> emit,
  ) async {
    if (state.status != ChallengeFormStatus.editing) return;
    final f = state.fields;
    final errors = _validate(f);
    if (errors.isNotEmpty) {
      return emit(state.copyWith(showErrors: true, errors: errors));
    }
    emit(
      state.copyWith(status: ChallengeFormStatus.saving, failure: () => null),
    );
    final (start, end) = ChallengeValidators.parseRange(f.range)!;
    final r = await _save(
      SaveChallengeParams(
        state.clubId,
        ChallengeDraft(
          description: f.description,
          start: start,
          end: end,
          metric: f.metric,
          amount: ChallengeValidators.parseGoal(f.goal)!,
        ),
        editing: state.editing,
      ),
    );
    emit(switch (r) {
      Ok() => state.copyWith(status: ChallengeFormStatus.saved),
      Err(:final failure) => state.copyWith(
        status: ChallengeFormStatus.editing,
        failure: () => ChallengeFailure.of(failure),
      ),
    });
  }
}
