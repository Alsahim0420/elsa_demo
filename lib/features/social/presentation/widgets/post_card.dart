import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/social_post.dart';
import '../bloc/post_actions/post_actions_bloc.dart';
import 'social_texts.dart';

/// Abre el perfil público de una persona.
void openAthlete(BuildContext context, String id) =>
    Navigator.of(context)
        .pushNamed(AppRoutes.athlete, arguments: AthleteArgs(id));

/// Tarjeta de una publicación (FEED-002, 003 y 007) conectada a las
/// acciones. En la lista abre el detalle; con [detail] muestra todo.
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.now,
    this.myId,
    this.detail = false,
    this.onComment,
    this.authorTappable = true,
  });

  final SocialPost post;
  final DateTime now;
  final String? myId;
  final bool detail;

  /// En el detalle: ir al campo de comentario.
  final VoidCallback? onComment;

  /// `false` en el perfil de la propia persona.
  final bool authorTappable;

  static const _previewLines = 6;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final icon = postIcon(s, post);
    final mine = post.author.id == myId;

    void open({bool comment = false}) => Navigator.of(context).pushNamed(
      AppRoutes.post,
      arguments: PostArgs(post.id, focusComment: comment),
    );

    return ElsaActivityCard(
      onTap: detail ? null : open,
      header: ElsaAuthorHeader(
        name: post.author.name,
        detail: s.socialWhen(post.createdAt, now),
        image: photoOf(post.author.photoUrl),
        icon: icon?.$1,
        iconLabel: icon?.$2,
        onTap: mine || !authorTappable
            ? null
            : () => openAthlete(context, post.author.id),
      ),
      title: post.title.isEmpty ? null : post.title,
      text: post.text.isEmpty ? null : post.text,
      textMaxLines: detail ? null : _previewLines,
      media: [
        switch (post.visual) {
          PostVisual.route => ElsaActivityPanel.route(label: s.feedRouteMap),
          PostVisual.heartRate => ElsaActivityPanel.heartRate(
            label: s.feedHeartRate,
          ),
          PostVisual.none => null,
        },
        for (final url in detail ? post.photos : post.photos.take(1))
          ElsaPostPhoto(
            image: NetworkImage(url),
            semanticLabel: s.feedPhotoLabel,
            errorLabel: s.feedPhotoError,
          ),
      ].nonNulls.toList(),
      metrics: figureMetrics(s, post.figures),
      reactions: ElsaReactionBar(
        likes: s.profileCount(post.likes),
        comments: s.profileCount(post.comments),
        liked: post.likedByMe,
        likeLabel: s.feedLikes(post.likes, liked: post.likedByMe),
        commentLabel: s.feedComments(post.comments),
        shareLabel: s.feedShare,
        onLike: () =>
            context.read<PostActionsBloc>().add(PostLikeToggled(post)),
        onComment: onComment ?? () => open(comment: true),
        // Compartir fuera de la app necesita un paquete sin acordar.
        onShare: () => showElsaToast(
          context,
          message: s.comingSoon,
          status: ElsaStatus.info,
        ),
      ),
      footnote: post.likes == 0 ? s.feedFirstLike : null,
    );
  }
}
