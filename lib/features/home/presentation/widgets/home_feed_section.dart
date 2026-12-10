import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../goals/presentation/widgets/goals_texts.dart';
import '../../domain/entities/feed.dart';
import '../bloc/home_feed/home_feed_bloc.dart';
import 'home_cards.dart';

/// Feed de Inicio: «FEED SOCIAL · n | MI FEED» y su contenido. El feed
/// social se ve con esqueletos hasta que exista «09 · Feed social».
class HomeFeedSection extends StatelessWidget {
  const HomeFeedSection({super.key, required this.onOpenSession});

  final ValueChanged<String> onOpenSession;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = context.watch<HomeFeedBloc>().state;
    final bloc = context.read<HomeFeedBloc>();
    final social = state.tab == HomeFeedTab.mine && state.socialLoaded
        ? s.homeFeedSocialCount(state.posts.length)
        : s.homeFeedSocial;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaSegmented<HomeFeedTab>(
          options: {
            HomeFeedTab.social: social,
            HomeFeedTab.mine: s.homeFeedMine,
          },
          selected: state.tab,
          onChanged: (tab) => bloc.add(HomeFeedTabChanged(tab)),
          semanticLabel: s.homeFeedLabel,
        ),
        const SizedBox(height: ElsaSpace.space4),
        ...switch (state.current) {
          HomeFeedStatus.loading => const [ElsaSkeletonListItem()],
          HomeFeedStatus.failure => [
            _Message(s.homeFeedError),
            const SizedBox(height: ElsaSpace.space4),
            ElsaButton(
              label: s.retry,
              onPressed: () => bloc.add(const HomeFeedRetried()),
              expand: true,
            ),
          ],
          HomeFeedStatus.ready =>
            state.tab == HomeFeedTab.social
                ? _social(context, state.posts)
                : _mine(context, state.myFeed ?? const MyFeed()),
        },
      ],
    );
  }

  List<Widget> _social(BuildContext context, List<SocialPost> posts) => [
    if (posts.isEmpty) _Message(context.strings.homeFeedEmpty),
    for (final p in posts) ...[
      if (p != posts.first) const SizedBox(height: ElsaSpace.space4),
      const ElsaSkeletonListItem(),
    ],
  ];

  List<Widget> _mine(BuildContext context, MyFeed feed) {
    final s = context.strings;
    if (feed.isEmpty) return [_Message(s.homeFeedEmpty)];
    Widget row(PlannedSession x) => Padding(
      padding: const EdgeInsets.only(bottom: ElsaSpace.space2),
      child: ElsaMediaRow(
        title: s.sessionTitleOf(x),
        body: s.homeSessionDate(x.date),
        thumbnail: false,
        onTap: () => onOpenSession(x.id),
      ),
    );
    return [
      if (feed.planned.isNotEmpty) ...[
        Semantics(
          header: true,
          child: Text(
            s.homePlannedActivities,
            style: context.elsaText.titleSection,
          ),
        ),
        const SizedBox(height: ElsaSpace.space3),
        for (final x in feed.planned) row(x),
      ],
      if (feed.done.isNotEmpty) ...[
        const SizedBox(height: ElsaSpace.space3),
        HomeOverline(s.homeDoneActivities),
        const SizedBox(height: ElsaSpace.space3),
        for (final x in feed.done) row(x),
      ],
    ];
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.elsaText.bodyMd.copyWith(
      color: context.elsaColors.textSecondary,
    ),
  );
}
