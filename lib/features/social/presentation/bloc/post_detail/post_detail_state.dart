part of 'post_detail_bloc.dart';

/// [unavailable]: se borró o ya no puedo verla.
enum PostDetailStatus { loading, ready, failure, unavailable }

enum CommentsStatus { loading, ready, failure }

enum PostDetailNotice { commentFailed, deleteCommentFailed }

final class PostDetailState {
  const PostDetailState({
    this.postId = '',
    this.status = PostDetailStatus.loading,
    this.post,
    this.commentsStatus = CommentsStatus.ready,
    this.comments = const [],
    this.commentsCursor,
    this.ownIds = const {},
    this.text = '',
    this.showErrors = false,
    this.sentId = 0,
    this.closed = false,
    this.notice,
    this.noticeId = 0,
  });

  final String postId;
  final PostDetailStatus status;
  final SocialPost? post;
  final CommentsStatus commentsStatus;
  final List<PostComment> comments;
  final String? commentsCursor;

  /// Comentarios escritos en esta visita (siempre al final).
  final Set<String> ownIds;
  final String text;
  final bool showErrors;

  /// Sube con cada comentario enviado (para bajar hasta él).
  final int sentId;

  /// La publicación se borró, se ocultó o se bloqueó a su autor: la
  /// pantalla se cierra.
  final bool closed;
  final PostDetailNotice? notice;
  final int noticeId;

  SocialFieldError? get commentError => SocialValidators.comment(text);

  /// Error que se muestra (solo tras intentar enviar).
  SocialFieldError? get visibleError => showErrors ? commentError : null;

  PostDetailState copyWith({
    String? postId,
    PostDetailStatus? status,
    SocialPost? post,
    CommentsStatus? commentsStatus,
    List<PostComment>? comments,
    String? Function()? commentsCursor,
    Set<String>? ownIds,
    String? text,
    bool? showErrors,
    int? sentId,
    bool? closed,
    PostDetailNotice? notice,
    int? noticeId,
  }) => PostDetailState(
    postId: postId ?? this.postId,
    status: status ?? this.status,
    post: post ?? this.post,
    commentsStatus: commentsStatus ?? this.commentsStatus,
    comments: comments ?? this.comments,
    commentsCursor: commentsCursor != null
        ? commentsCursor()
        : this.commentsCursor,
    ownIds: ownIds ?? this.ownIds,
    text: text ?? this.text,
    showErrors: showErrors ?? this.showErrors,
    sentId: sentId ?? this.sentId,
    closed: closed ?? this.closed,
    notice: notice ?? this.notice,
    noticeId: noticeId ?? this.noticeId,
  );
}
