part of 'compose_post_bloc.dart';

sealed class ComposePostEvent {
  const ComposePostEvent();
}

/// Abrir (o «Reintentar»): [source] dice qué se comparte.
final class ComposePostStarted extends ComposePostEvent {
  const ComposePostStarted(this.source);
  final PostSource source;
}

final class ComposeTitleChanged extends ComposePostEvent {
  const ComposeTitleChanged(this.title);
  final String title;
}

final class ComposeTextChanged extends ComposePostEvent {
  const ComposeTextChanged(this.text);
  final String text;
}

final class ComposeVisibilityChanged extends ComposePostEvent {
  const ComposeVisibilityChanged(this.visibility);
  final ActivityVisibility visibility;
}

final class ComposePhotoRequested extends ComposePostEvent {
  const ComposePhotoRequested();
}

final class ComposePostSubmitted extends ComposePostEvent {
  const ComposePostSubmitted();
}
