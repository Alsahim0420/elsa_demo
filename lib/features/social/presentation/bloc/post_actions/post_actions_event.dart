part of 'post_actions_bloc.dart';

sealed class PostActionsEvent {
  const PostActionsEvent();
}

final class PostLikeToggled extends PostActionsEvent {
  const PostLikeToggled(this.post);

  /// Como se ve al tocar: da o quita el «me gusta».
  final SocialPost post;
}

final class PostHidden extends PostActionsEvent {
  const PostHidden(this.postId);
  final String postId;
}

/// «Deshacer» del aviso al ocultar.
final class PostHideUndone extends PostActionsEvent {
  const PostHideUndone(this.postId);
  final String postId;
}

final class PostDeleted extends PostActionsEvent {
  const PostDeleted(this.postId);
  final String postId;
}

final class PostVisibilitySaved extends PostActionsEvent {
  const PostVisibilitySaved(this.postId, this.visibility);
  final String postId;
  final ActivityVisibility visibility;
}

final class PostReported extends PostActionsEvent {
  const PostReported(this.postId, this.reason);
  final String postId;
  final ReportReason reason;
}

/// Seguir, o dejar de seguir ya confirmado.
final class AthleteFollowChanged extends PostActionsEvent {
  const AthleteFollowChanged(this.athleteId, {required this.following});
  final String athleteId;
  final bool following;
}

final class AthleteBlockConfirmed extends PostActionsEvent {
  const AthleteBlockConfirmed(this.athleteId);
  final String athleteId;
}
