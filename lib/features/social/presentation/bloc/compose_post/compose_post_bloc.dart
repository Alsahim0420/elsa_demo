import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../profile/domain/entities/profile.dart';
import '../../../domain/entities/social_failure.dart';
import '../../../domain/entities/social_post.dart';
import '../../../domain/usecases/create_post.dart';
import '../../../domain/usecases/pick_post_photo.dart';
import '../../../domain/usecases/prepare_post.dart';
import '../../../domain/validators/social_validators.dart';

part 'compose_post_event.dart';
part 'compose_post_state.dart';

/// Compartir una sesión hecha o publicar un texto. Los errores salen de los
/// validadores y se ven tras el primer intento, como en los formularios de
/// acceso.
class ComposePostBloc extends Bloc<ComposePostEvent, ComposePostState> {
  ComposePostBloc({
    required this._prepare,
    required this._create,
    required this._pickPhoto,
  }) : super(const ComposePostState()) {
    on<ComposePostStarted>(_onStarted);
    on<ComposeTitleChanged>(
      (e, emit) => _edit(emit, state.draft.copyWith(title: e.title)),
    );
    on<ComposeTextChanged>(
      (e, emit) => _edit(emit, state.draft.copyWith(text: e.text)),
    );
    on<ComposeVisibilityChanged>(
      (e, emit) => _edit(emit, state.draft.copyWith(visibility: e.visibility)),
    );
    on<ComposePhotoRequested>((e, emit) async {
      if (await _pickPhoto(const NoParams()) is Err) {
        emit(state.copyWith(photoFailedId: state.photoFailedId + 1));
      }
    });
    on<ComposePostSubmitted>(_onSubmitted);
  }

  final PreparePost _prepare;
  final CreatePost _create;
  final PickPostPhoto _pickPhoto;

  void _edit(Emitter<ComposePostState> emit, PostDraft draft) =>
      emit(state.copyWith(draft: draft, failure: () => null));

  Future<void> _onStarted(
    ComposePostStarted e,
    Emitter<ComposePostState> emit,
  ) async {
    emit(
      state.copyWith(
        sessionId: () => e.sessionId,
        status: ComposeStatus.loading,
      ),
    );
    emit(switch (await _prepare(e.sessionId)) {
      Ok(:final value) => state.copyWith(
        status: ComposeStatus.editing,
        draft: value,
      ),
      Err() => state.copyWith(status: ComposeStatus.loadFailed),
    });
  }

  Future<void> _onSubmitted(
    ComposePostSubmitted e,
    Emitter<ComposePostState> emit,
  ) async {
    if (state.status != ComposeStatus.editing) return;
    if (!state.isValid) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: ComposeStatus.sending, failure: () => null));
    emit(switch (await _create(state.draft)) {
      Ok() => state.copyWith(status: ComposeStatus.sent),
      Err(:final failure) => state.copyWith(
        status: ComposeStatus.editing,
        failure: () => failure is SocialFailure
            ? failure
            : const SocialFailure(SocialFailureType.unknown),
      ),
    });
  }
}
