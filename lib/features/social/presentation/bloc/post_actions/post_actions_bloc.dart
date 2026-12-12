import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../profile/domain/entities/profile.dart';
import '../../../domain/entities/report_reason.dart';
import '../../../domain/entities/social_post.dart';
import '../../../domain/usecases/block_athlete.dart';
import '../../../domain/usecases/change_post_visibility.dart';
import '../../../domain/usecases/delete_post.dart';
import '../../../domain/usecases/report_post.dart';
import '../../../domain/usecases/set_following.dart';
import '../../../domain/usecases/set_post_hidden.dart';
import '../../../domain/usecases/toggle_like.dart';

part 'post_actions_event.dart';
part 'post_actions_state.dart';

/// Lo que se hace sobre publicaciones y personas desde cualquier pantalla.
/// El cambio llega a las listas por los cambios del repositorio; aquí solo
/// queda el aviso (éxito, o error cuando se revirtió).
class PostActionsBloc extends Bloc<PostActionsEvent, PostActionsState> {
  PostActionsBloc({
    required this._toggleLike,
    required this._setHidden,
    required this._deletePost,
    required this._changeVisibility,
    required this._setFollowing,
    required this._report,
    required this._block,
  }) : super(const PostActionsState()) {
    on<PostLikeToggled>(
      (e, emit) => _run(
        emit,
        _toggleLike(LikeParams(e.post.id, liked: !e.post.likedByMe)),
        failed: PostNotice.likeFailed,
      ),
    );
    on<PostHidden>(
      (e, emit) => _run(
        emit,
        _setHidden(HideParams(e.postId, hidden: true)),
        done: PostNotice.hidden,
        failed: PostNotice.actionFailed,
        postId: e.postId,
      ),
    );
    on<PostHideUndone>(
      (e, emit) => _run(
        emit,
        _setHidden(HideParams(e.postId, hidden: false)),
        failed: PostNotice.actionFailed,
      ),
    );
    on<PostDeleted>(
      (e, emit) => _run(
        emit,
        _deletePost(e.postId),
        done: PostNotice.deleted,
        failed: PostNotice.deleteFailed,
      ),
    );
    on<PostVisibilitySaved>(
      (e, emit) => _run(
        emit,
        _changeVisibility(VisibilityParams(e.postId, e.visibility)),
        done: PostNotice.visibilitySaved,
        failed: PostNotice.actionFailed,
      ),
    );
    on<PostReported>(
      (e, emit) => _run(
        emit,
        _report(ReportParams(e.postId, e.reason)),
        done: PostNotice.reported,
        failed: PostNotice.actionFailed,
      ),
    );
    on<AthleteFollowChanged>(
      (e, emit) => _run(
        emit,
        _setFollowing(FollowParams(e.athleteId, following: e.following)),
        failed: PostNotice.followFailed,
      ),
    );
    on<AthleteBlockConfirmed>(
      (e, emit) => _run(
        emit,
        _block(e.athleteId),
        done: PostNotice.blocked,
        failed: PostNotice.actionFailed,
      ),
    );
  }

  final ToggleLike _toggleLike;
  final SetPostHidden _setHidden;
  final DeletePost _deletePost;
  final ChangePostVisibility _changeVisibility;
  final SetFollowing _setFollowing;
  final ReportPost _report;
  final BlockAthlete _block;

  Future<void> _run(
    Emitter<PostActionsState> emit,
    Future<Result<void>> action, {
    required PostNotice failed,
    PostNotice? done,
    String? postId,
  }) async {
    final notice = await action is Ok ? done : failed;
    if (notice != null) emit(state.notify(notice, postId: postId));
  }
}
