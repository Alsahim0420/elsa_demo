import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../social/domain/entities/social_page.dart';
import '../../../social/presentation/bloc/post_list/post_list_bloc.dart';
import '../../../social/presentation/widgets/post_list_sliver.dart';
import '../../../social/presentation/widgets/social_texts.dart';

/// Pestañas del feed de Inicio.
enum HomeFeedTab { social, mine }

/// Feed de Inicio (FEED-002 a FEED-007): «Feed social | Mi feed», chips y
/// publicaciones. Es un sliver: las tarjetas se crean al desplazarse.
class HomeFeedSliver extends StatefulWidget {
  const HomeFeedSliver({super.key});

  @override
  State<HomeFeedSliver> createState() => _HomeFeedSliverState();
}

class _HomeFeedSliverState extends State<HomeFeedSliver> {
  HomeFeedTab _tab = HomeFeedTab.social;

  static const _side = EdgeInsets.symmetric(horizontal: ElsaSpace.space4);

  void _failed(BuildContext context, PostListState _) => showElsaToast(
    context,
    message: context.strings.feedRefreshFailed,
    status: ElsaStatus.danger,
  );

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final social = _tab == HomeFeedTab.social;
    final feed = context.watch<SocialFeedBloc>().state;
    // Penpot no muestra los chips en error ni vacío. Con un filtro puesto
    // siguen a la vista (propuesto): si no, no habría cómo quitarlo.
    final chips =
        social &&
        (feed.filter != FeedFilter.all ||
            feed.status == PostListStatus.loading ||
            (feed.status == PostListStatus.ready && !feed.isEmpty));

    return MultiBlocListener(
      // Avisa solo el feed que se está viendo.
      listeners: [
        BlocListener<SocialFeedBloc, PostListState>(
          listenWhen: (a, b) =>
              social && a.refreshFailedId != b.refreshFailedId,
          listener: _failed,
        ),
        BlocListener<MyFeedBloc, PostListState>(
          listenWhen: (a, b) =>
              !social && a.refreshFailedId != b.refreshFailedId,
          listener: _failed,
        ),
      ],
      child: SliverMainAxisGroup(
        slivers: [
          SliverPadding(
            padding: _side,
            sliver: SliverToBoxAdapter(
              child: ElsaSegmented<HomeFeedTab>(
                options: {
                  HomeFeedTab.social: s.homeFeedSocial,
                  HomeFeedTab.mine: s.homeFeedMine,
                },
                selected: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
                semanticLabel: s.homeFeedLabel,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: ElsaSpace.space4)),
          if (chips)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: ElsaSpace.space4),
                child: ElsaChipTabs<FeedFilter>(
                  options: feedFilterOptions(s),
                  selected: feed.filter,
                  semanticLabel: s.feedFilterLabel,
                  onChanged: (f) => context.read<SocialFeedBloc>().add(
                    PostListFilterChanged(f),
                  ),
                ),
              ),
            ),
          SliverPadding(
            padding: _side,
            sliver: social
                ? PostListSliver<SocialFeedBloc>(
                    key: const ValueKey(HomeFeedTab.social),
                    empty: (context) => _emptySocial(context, feed),
                  )
                : PostListSliver<MyFeedBloc>(
                    key: const ValueKey(HomeFeedTab.mine),
                    empty: (_) => FeedEmptyState(
                      icon: ElsaIcons.tray,
                      title: s.feedMineEmptyTitle,
                      message: s.feedMineEmptyBody,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _emptySocial(BuildContext context, PostListState feed) {
    final s = context.strings;
    if (feed.followsAnyone && feed.filter != FeedFilter.all) {
      return FeedEmptyState(
        icon: ElsaIcons.tray,
        title: s.feedFilterEmptyTitle,
        message: s.feedFilterEmptyBody,
      );
    }
    return FeedEmptyState(
      title: feed.followsAnyone ? s.feedQuietTitle : s.feedNoFollowingTitle,
      message: feed.followsAnyone ? s.feedQuietBody : s.feedNoFollowingBody,
      actionLabel: s.discoverTitle,
      onAction: () => Navigator.of(context).pushNamed(AppRoutes.discover),
    );
  }
}
