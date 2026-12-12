part of 'post_detail_bloc.dart';

sealed class PostDetailEvent {
  const PostDetailEvent();
}

/// Abrir, o «Reintentar».
final class PostDetailStarted extends PostDetailEvent {
  const PostDetailStarted(this.postId);
  final String postId;
}

/// Más comentarios, o «Reintentar» si fallaron.
final class PostCommentsMoreRequested extends PostDetailEvent {
  const PostCommentsMoreRequested();
}

final class PostCommentChanged extends PostDetailEvent {
  const PostCommentChanged(this.text);
  final String text;
}

final class PostCommentSubmitted extends PostDetailEvent {
  const PostCommentSubmitted();
}

/// Borrar un comentario mío, ya confirmado.
final class PostCommentDeleted extends PostDetailEvent {
  const PostCommentDeleted(this.commentId);
  final String commentId;
}

final class _PostDetailChanged extends PostDetailEvent {
  const _PostDetailChanged(this.change);
  final SocialChange change;
}
