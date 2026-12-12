import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/post_comment.dart';
import '../../../domain/entities/social_change.dart';
import '../../../domain/entities/social_failure.dart';
import '../../../domain/entities/social_post.dart';
import '../../../domain/usecases/add_comment.dart';
import '../../../domain/usecases/delete_comment.dart';
import '../../../domain/usecases/get_comments.dart';
import '../../../domain/usecases/get_post.dart';
import '../../../domain/usecases/watch_social.dart';
import '../../../domain/validators/social_validators.dart';

part 'post_detail_event.dart';
part 'post_detail_state.dart';

/// Detalle de una publicación con sus comentarios. Comentar y borrar un
/// comentario se ven al instante y se revierten si fallan.
class PostDetailBloc extends Bloc<PostDetailEvent, PostDetailState> {
  PostDetailBloc({
    required this._getPost,
    required this._getComments,
    required this._addComment,
    required this._deleteComment,
    required this._watchSocial,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const PostDetailState()) {
    on<PostDetailStarted>(_onStarted);
    on<PostCommentsMoreRequested>(_onMore);
    on<PostCommentChanged>(
      (e, emit) => emit(state.copyWith(text: e.text, showErrors: false)),
    );
    on<PostCommentSubmitted>(_onSubmitted);
    on<PostCommentDeleted>(_onDeleted);
    on<_PostDetailChanged>(_onChanged);
    _changes = _watchSocial().listen((c) => add(_PostDetailChanged(c)));
  }

  final GetPost _getPost;
  final GetComments _getComments;
  final AddComment _addComment;
  final DeleteComment _deleteComment;
  final WatchSocial _watchSocial;
  final DateTime Function() _now;
  late final StreamSubscription<SocialChange> _changes;
  int _drafts = 0;

  String? get myId => _watchSocial.me?.id;
  DateTime now() => _now();

  Future<void> _onStarted(
    PostDetailStarted e,
    Emitter<PostDetailState> emit,
  ) async {
    emit(state.copyWith(postId: e.postId, status: PostDetailStatus.loading));
    switch (await _getPost(e.postId)) {
      case Ok(:final value):
        emit(state.copyWith(status: PostDetailStatus.ready, post: value));
        await _loadComments(emit);
      case Err(:final failure):
        emit(
          state.copyWith(
            status: failure == const SocialFailure(SocialFailureType.notFound)
                ? PostDetailStatus.unavailable
                : PostDetailStatus.failure,
          ),
        );
    }
  }

  Future<void> _onMore(
    PostCommentsMoreRequested e,
    Emitter<PostDetailState> emit,
  ) async {
    if (state.commentsStatus == CommentsStatus.loading) return;
    if (state.commentsStatus == CommentsStatus.ready &&
        state.commentsCursor == null) {
      return;
    }
    await _loadComments(emit);
  }

  Future<void> _loadComments(Emitter<PostDetailState> emit) async {
    emit(state.copyWith(commentsStatus: CommentsStatus.loading));
    final r = await _getComments(
      CommentsQuery(state.postId, cursor: state.commentsCursor),
    );
    switch (r) {
      case Ok(:final value):
        final known = {for (final c in state.comments) c.id};
        // Lo que escribí ahora va al final, después de lo que falte cargar.
        final mine = [
          for (final c in state.comments)
            if (state.ownIds.contains(c.id)) c,
        ];
        emit(
          state.copyWith(
            commentsStatus: CommentsStatus.ready,
            commentsCursor: () => value.nextCursor,
            comments: [
              for (final c in state.comments)
                if (!state.ownIds.contains(c.id)) c,
              for (final c in value.items)
                if (known.add(c.id)) c,
              ...mine,
            ],
          ),
        );
      case Err():
        emit(state.copyWith(commentsStatus: CommentsStatus.failure));
    }
  }

  Future<void> _onSubmitted(
    PostCommentSubmitted e,
    Emitter<PostDetailState> emit,
  ) async {
    final author = _watchSocial.me;
    if (state.commentError != null || author == null) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    final text = state.text.trim();
    final draft = PostComment(
      id: 'draft-${_drafts++}',
      author: author,
      text: text,
      createdAt: _now(),
      sending: true,
    );
    emit(
      state.copyWith(
        text: '',
        showErrors: false,
        sentId: state.sentId + 1,
        comments: [...state.comments, draft],
        ownIds: {...state.ownIds, draft.id},
      ),
    );
    switch (await _addComment(NewComment(state.postId, text))) {
      case Ok(:final value):
        // Si una página cargada mientras tanto ya lo traía, no se repite.
        final already = state.comments.any((c) => c.id == value.id);
        emit(
          state.copyWith(
            comments: [
              for (final c in state.comments)
                if (c.id != draft.id) c else if (!already) value,
            ],
            ownIds: {...state.ownIds, value.id},
          ),
        );
      case Err():
        // Se devuelve el texto para no perderlo, salvo que ya escriba otro.
        emit(
          state.copyWith(
            comments: [...state.comments.where((c) => c.id != draft.id)],
            text: state.text.isEmpty ? text : null,
            notice: PostDetailNotice.commentFailed,
            noticeId: state.noticeId + 1,
          ),
        );
    }
  }

  Future<void> _onDeleted(
    PostCommentDeleted e,
    Emitter<PostDetailState> emit,
  ) async {
    final i = state.comments.indexWhere((c) => c.id == e.commentId);
    if (i < 0 || state.comments[i].sending) return;
    final comment = state.comments[i];
    emit(
      state.copyWith(
        comments: [...state.comments.where((c) => c.id != e.commentId)],
      ),
    );
    final r = await _deleteComment(CommentRef(state.postId, e.commentId));
    if (r is! Err) return;
    final back = [...state.comments];
    back.insert(i > back.length ? back.length : i, comment);
    emit(
      state.copyWith(
        comments: back,
        notice: PostDetailNotice.deleteCommentFailed,
        noticeId: state.noticeId + 1,
      ),
    );
  }

  void _onChanged(_PostDetailChanged e, Emitter<PostDetailState> emit) {
    switch (e.change) {
      case PostChanged(:final post) when post.id == state.post?.id:
        emit(state.copyWith(post: post));
      case PostRemoved(:final postId) when postId == state.postId:
        emit(state.copyWith(closed: true));
      case AthleteBlocked(:final athleteId):
        emit(
          state.copyWith(
            closed: athleteId == state.post?.author.id ? true : null,
            comments: [
              ...state.comments.where((c) => c.author.id != athleteId),
            ],
          ),
        );
      default:
        break;
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
