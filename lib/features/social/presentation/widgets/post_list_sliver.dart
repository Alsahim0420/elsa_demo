import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/post_list/post_list_bloc.dart';
import 'post_card.dart';

/// Lista de publicaciones de [B] dentro de un `CustomScrollView`: carga
/// (esqueletos de FEED-004), error, vacío ([empty]) y tarjetas. Al
/// construirse el final pide la página siguiente.
class PostListSliver<B extends PostListBloc> extends StatelessWidget {
  const PostListSliver({
    super.key,
    required this.empty,
    this.authorTappable = true,
  });

  final WidgetBuilder empty;
  final bool authorTappable;

  static const _gap = ElsaSpace.space4;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<B>();
    final state = context.watch<B>().state;
    final posts = state.posts;

    if (state.status == PostListStatus.failure) {
      return SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              icon: ElsaIcons.x,
              title: s.homeFeedError,
              message: s.feedErrorMessage,
            ),
            const SizedBox(height: _gap),
            ElsaButton(
              label: s.retry,
              expand: true,
              onPressed: () => bloc.add(const PostListRetried()),
            ),
          ],
        ),
      );
    }
    if (state.status == PostListStatus.loading) {
      return const SliverToBoxAdapter(
        child: Column(
          children: [
            ElsaSkeletonListItem(),
            SizedBox(height: _gap),
            ElsaSkeletonListItem(),
          ],
        ),
      );
    }
    // Si todo lo cargado se quitó pero hay más, se pide antes de decir
    // «vacío».
    if (posts.isEmpty && !state.hasMore) {
      return SliverToBoxAdapter(child: empty(context));
    }

    void more() => bloc.add(const PostListMoreRequested());
    final now = DateTime.now();
    return SliverList.builder(
      itemCount: posts.length + 1,
      findChildIndexCallback: (key) {
        final i = posts.indexWhere((p) => ValueKey(p.id) == key);
        return i < 0 ? null : i;
      },
      itemBuilder: (context, i) {
        if (i == posts.length) {
          return switch (state.moreStatus) {
            MoreStatus.failure => ElsaListFooter.message(
              message: s.feedMoreError,
              actionLabel: s.retry,
              onAction: more,
            ),
            _ when state.hasMore => _LoadMore(
              key: ValueKey('more-${state.cursor}-${state.refreshing}'),
              onVisible: more,
            ),
            _ when state.paged => ElsaListFooter.message(message: s.feedEnd),
            _ => const SizedBox.shrink(),
          };
        }
        final post = posts[i];
        return Padding(
          key: ValueKey(post.id),
          padding: const EdgeInsets.only(bottom: _gap),
          child: PostCard(
            post: post,
            now: now,
            myId: bloc.myId(),
            authorTappable: authorTappable,
          ),
        );
      },
    );
  }
}

/// Esqueleto del final: al aparecer pide la página siguiente (una vez por
/// cursor, y otra al terminar un refresco, que descarta la anterior).
class _LoadMore extends StatefulWidget {
  const _LoadMore({super.key, required this.onVisible});

  final VoidCallback onVisible;

  @override
  State<_LoadMore> createState() => _LoadMoreState();
}

class _LoadMoreState extends State<_LoadMore> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onVisible();
    });
  }

  @override
  Widget build(BuildContext context) => const ElsaListFooter.loading();
}

/// Vacío de FEED-004: estado con UsersThree y, debajo, una acción.
class FeedEmptyState extends StatelessWidget {
  const FeedEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = ElsaIcons.usersThree,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ElsaScreenState(
        kind: ElsaScreenStateKind.empty,
        icon: icon,
        title: title,
        message: message,
      ),
      if (actionLabel != null) ...[
        const SizedBox(height: ElsaSpace.space4),
        ElsaButton(label: actionLabel!, expand: true, onPressed: onAction),
      ],
    ],
  );
}
