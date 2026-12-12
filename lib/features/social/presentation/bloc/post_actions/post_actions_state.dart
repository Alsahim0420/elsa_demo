part of 'post_actions_bloc.dart';

enum PostNotice {
  likeFailed,
  followFailed,
  hidden,
  deleted,
  deleteFailed,
  visibilitySaved,
  reported,
  blocked,
  actionFailed,
}

final class PostActionsState {
  const PostActionsState({this.notice, this.noticeId = 0, this.postId});

  final PostNotice? notice;

  /// Sube con cada aviso (para mostrarlo una sola vez).
  final int noticeId;

  /// Publicación del aviso «Deshacer».
  final String? postId;

  PostActionsState copyWith({
    PostNotice? notice,
    int? noticeId,
    String? Function()? postId,
  }) => PostActionsState(
    notice: notice ?? this.notice,
    noticeId: noticeId ?? this.noticeId,
    postId: postId != null ? postId() : this.postId,
  );

  PostActionsState notify(PostNotice notice, {String? postId}) =>
      copyWith(notice: notice, noticeId: noticeId + 1, postId: () => postId);
}
