import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/post_comment.dart';
import '../../domain/entities/social_post.dart';
import '../../domain/validators/social_validators.dart';
import '../bloc/post_actions/post_actions_bloc.dart';
import '../bloc/post_detail/post_detail_bloc.dart';
import '../widgets/post_card.dart';
import '../widgets/social_dialogs.dart';
import '../widgets/social_texts.dart';
import 'post_visibility_page.dart';

enum _PostOption { visibility, delete, hide, report, block }

/// Detalle de una publicación con comentarios (propuesto: Penpot solo trae
/// la tarjeta). El menú ⋯ cambia según sea mía o de otra persona.
class PostDetailPage extends StatelessWidget {
  const PostDetailPage({super.key, required this.args});

  final PostArgs args;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            sl<PostDetailBloc>()..add(PostDetailStarted(args.postId)),
      ),
      BlocProvider.value(value: sl<PostActionsBloc>()),
    ],
    child: _PostDetailView(focusComment: args.focusComment),
  );
}

class _PostDetailView extends StatefulWidget {
  const _PostDetailView({required this.focusComment});

  final bool focusComment;

  @override
  State<_PostDetailView> createState() => _PostDetailViewState();
}

class _PostDetailViewState extends State<_PostDetailView> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _input.addListener(() {
      final bloc = context.read<PostDetailBloc>();
      if (_input.text != bloc.state.text) {
        bloc.add(PostCommentChanged(_input.text));
      }
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!_scroll.hasClients) return;
    final end = _scroll.position.maxScrollExtent;
    if (ElsaMotion.reduce(context)) {
      _scroll.jumpTo(end);
    } else {
      _scroll.animateTo(
        end,
        duration: ElsaMotion.normal,
        curve: ElsaMotion.standard,
      );
    }
  });

  Future<void> _menu(BuildContext anchor, SocialPost post, bool mine) async {
    final s = context.strings;
    final option = await showElsaContextMenu<_PostOption>(
      context: context,
      anchor: anchor,
      items: [
        if (mine) ...[
          ElsaContextMenuItem(
            value: _PostOption.visibility,
            label: s.postVisibility,
          ),
          ElsaContextMenuItem(value: _PostOption.delete, label: s.postDelete),
        ] else ...[
          ElsaContextMenuItem(value: _PostOption.hide, label: s.postHide),
          ElsaContextMenuItem(value: _PostOption.report, label: s.postReport),
          ElsaContextMenuItem(
            value: _PostOption.block,
            label: s.blockPerson(post.author.name),
          ),
        ],
      ],
    );
    if (!mounted || option == null) return;
    switch (option) {
      case _PostOption.visibility:
        await editVisibility(context, post);
      case _PostOption.delete:
        await confirmDeletePost(context, post);
      case _PostOption.hide:
        context.read<PostActionsBloc>().add(PostHidden(post.id));
      case _PostOption.report:
        await reportPost(context, post);
      case _PostOption.block:
        await confirmBlock(context, post.author.id, post.author.name);
    }
  }

  Future<void> _deleteComment(PostComment c) async {
    final s = context.strings;
    final bloc = context.read<PostDetailBloc>();
    if (await confirmSocial(
      context,
      title: s.commentDeleteTitle,
      message: s.cantUndo,
      confirm: s.postDeleteConfirm,
    )) {
      if (!bloc.isClosed) bloc.add(PostCommentDeleted(c.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<PostDetailBloc>();
    return MultiBlocListener(
      listeners: [
        // Se borró, se ocultó o se bloqueó al autor: fuera de aquí.
        BlocListener<PostDetailBloc, PostDetailState>(
          listenWhen: (a, b) => !a.closed && b.closed,
          listener: (context, _) {
            final route = ModalRoute.of(context);
            if (route != null && route.isActive) {
              Navigator.of(context).popUntil((r) => r == route);
              Navigator.of(context).pop();
            }
          },
        ),
        BlocListener<PostDetailBloc, PostDetailState>(
          listenWhen: (a, b) => a.text != b.text,
          listener: (context, state) {
            if (state.text != _input.text) _input.text = state.text;
          },
        ),
        BlocListener<PostDetailBloc, PostDetailState>(
          listenWhen: (a, b) => a.sentId != b.sentId,
          listener: (_, _) => _toEnd(),
        ),
        BlocListener<PostDetailBloc, PostDetailState>(
          listenWhen: (a, b) => a.noticeId != b.noticeId,
          listener: (context, state) => showElsaToast(
            context,
            message: switch (state.notice!) {
              PostDetailNotice.commentFailed => s.commentFailed,
              PostDetailNotice.deleteCommentFailed => s.commentDeleteFailed,
            },
            status: ElsaStatus.danger,
          ),
        ),
      ],
      child: BlocBuilder<PostDetailBloc, PostDetailState>(
        builder: (context, state) {
          final post = state.post;
          final ready = state.status == PostDetailStatus.ready && post != null;
          final mine = post != null && post.author.id == bloc.myId;
          return ElsaPageScaffold(
            title: s.postTitle,
            scrollable: false,
            trailing: ready
                ? Builder(
                    builder: (anchor) => ElsaIconButton(
                      icon: ElsaIcons.dotsThreeOutline,
                      semanticLabel: s.moreOptions,
                      onPressed: () => _menu(anchor, post, mine),
                    ),
                  )
                : null,
            body: switch (state.status) {
              PostDetailStatus.loading => const SingleChildScrollView(
                padding: ElsaPageScaffold.contentPadding,
                child: Column(
                  children: [
                    ElsaSkeletonListItem(),
                    SizedBox(height: ElsaSpace.space4),
                    ElsaSkeletonListItem(),
                  ],
                ),
              ),
              PostDetailStatus.failure => SingleChildScrollView(
                child: ElsaScreenState(
                  kind: ElsaScreenStateKind.error,
                  icon: ElsaIcons.x,
                  title: s.postError,
                  message: s.feedErrorMessage,
                  actionLabel: s.retry,
                  onAction: () => bloc.add(PostDetailStarted(state.postId)),
                ),
              ),
              PostDetailStatus.unavailable => SingleChildScrollView(
                child: ElsaScreenState(
                  kind: ElsaScreenStateKind.empty,
                  title: s.postGoneTitle,
                  message: s.postGoneBody,
                ),
              ),
              PostDetailStatus.ready => _content(context, state, post!),
            },
          );
        },
      ),
    );
  }

  Widget _content(
    BuildContext context,
    PostDetailState state,
    SocialPost post,
  ) {
    final s = context.strings;
    final bloc = context.read<PostDetailBloc>();
    final now = bloc.now();
    final comments = state.comments;
    final loaded = state.commentsStatus == CommentsStatus.ready;
    const gap = SizedBox(height: ElsaSpace.space4);
    void more() => bloc.add(const PostCommentsMoreRequested());

    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: ElsaPageScaffold.contentPadding,
            children: [
              PostCard(
                post: post,
                now: now,
                myId: bloc.myId,
                detail: true,
                onComment: _focus.requestFocus,
              ),
              const SizedBox(height: ElsaSpace.space6),
              Semantics(
                header: true,
                child: Text(s.commentsTitle, style: context.elsaText.titleMd),
              ),
              if (loaded && comments.isEmpty) ...[
                gap,
                Text(
                  s.commentsEmpty,
                  style: context.elsaText.bodySm.copyWith(
                    color: context.elsaColors.textSecondary,
                  ),
                ),
              ],
              for (final c in comments) ...[
                gap,
                _comment(context, c, now, mine: c.author.id == bloc.myId),
              ],
              gap,
              switch (state.commentsStatus) {
                CommentsStatus.loading => const ElsaListFooter.loading(),
                CommentsStatus.failure => ElsaListFooter.message(
                  message: s.commentsError,
                  actionLabel: s.retry,
                  onAction: more,
                ),
                CommentsStatus.ready when state.commentsCursor != null =>
                  Center(
                    child: ElsaButton(
                      label: s.commentsMore,
                      variant: ElsaButtonVariant.text,
                      onPressed: more,
                    ),
                  ),
                CommentsStatus.ready => const SizedBox.shrink(),
              },
            ],
          ),
        ),
        _CommentInput(
          controller: _input,
          focusNode: _focus,
          autofocus: widget.focusComment,
          errorText: socialFieldError(
            s,
            state.visibleError,
            SocialValidators.maxComment,
          ),
        ),
      ],
    );
  }

  Widget _comment(
    BuildContext context,
    PostComment c,
    DateTime now, {
    required bool mine,
  }) {
    final s = context.strings;
    return ElsaCommentTile(
      key: ValueKey(c.id),
      name: c.author.name,
      detail: s.socialWhen(c.createdAt, now),
      text: c.text,
      image: photoOf(c.author.photoUrl),
      sending: c.sending,
      onAuthor: mine ? null : () => openAthlete(context, c.author.id),
      actionLabel: mine && !c.sending ? s.commentDelete : null,
      onAction: () => _deleteComment(c),
    );
  }
}

/// Campo de comentario, pegado abajo (y sobre el teclado).
class _CommentInput extends StatefulWidget {
  const _CommentInput({
    required this.controller,
    required this.focusNode,
    required this.autofocus,
    this.errorText,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool autofocus;
  final String? errorText;

  @override
  State<_CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<_CommentInput> {
  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.focusNode.requestFocus();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ElsaChatInput(
      controller: widget.controller,
      focusNode: widget.focusNode,
      placeholder: s.commentPlaceholder,
      sendLabel: s.commentSend,
      errorText: widget.errorText,
      onSend: () =>
          context.read<PostDetailBloc>().add(const PostCommentSubmitted()),
    );
  }
}
