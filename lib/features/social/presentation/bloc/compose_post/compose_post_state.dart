part of 'compose_post_bloc.dart';

enum ComposeStatus { loading, loadFailed, editing, sending, sent }

final class ComposePostState {
  const ComposePostState({
    this.status = ComposeStatus.loading,
    this.source = const PostSource(),
    this.draft = const PostDraft(),
    this.showErrors = false,
    this.failure,
    this.photoFailedId = 0,
  });

  final ComposeStatus status;
  final PostSource source;
  final PostDraft draft;
  final bool showErrors;
  final SocialFailure? failure;

  /// Sube cada vez que elegir foto no está disponible.
  final int photoFailedId;

  SocialFieldError? get _title =>
      draft.hasTitle ? SocialValidators.title(draft.title) : null;
  SocialFieldError? get _text =>
      SocialValidators.text(draft.text, optional: draft.hasTitle);

  SocialFieldError? get titleError => showErrors ? _title : null;
  SocialFieldError? get textError => showErrors ? _text : null;
  bool get isValid => _title == null && _text == null;

  ComposePostState copyWith({
    ComposeStatus? status,
    PostSource? source,
    PostDraft? draft,
    bool? showErrors,
    SocialFailure? Function()? failure,
    int? photoFailedId,
  }) => ComposePostState(
    status: status ?? this.status,
    source: source ?? this.source,
    draft: draft ?? this.draft,
    showErrors: showErrors ?? this.showErrors,
    failure: failure != null ? failure() : this.failure,
    photoFailedId: photoFailedId ?? this.photoFailedId,
  );
}
