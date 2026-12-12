import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/athlete.dart';
import '../bloc/discover/discover_bloc.dart';
import '../bloc/post_actions/post_actions_bloc.dart';
import '../widgets/post_card.dart';
import '../widgets/social_dialogs.dart';
import '../widgets/social_texts.dart';

/// `FEED-011 · Descubrir deportistas`: sugeridos, búsqueda y seguir.
class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => sl<DiscoverBloc>()..add(const DiscoverStarted()),
      ),
      BlocProvider.value(value: sl<PostActionsBloc>()),
    ],
    child: _DiscoverView(onToggleTheme: onToggleTheme),
  );
}

class _DiscoverView extends StatelessWidget {
  const _DiscoverView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<DiscoverBloc>();
    final state = context.watch<DiscoverBloc>().state;
    const gap = SizedBox(height: ElsaSpace.space4);
    return ElsaPageScaffold(
      title: s.discoverTitle,
      onToggleTheme: onToggleTheme,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaTextField(
            semanticLabel: s.discoverSearch,
            placeholder: s.discoverSearch,
            textInputAction: TextInputAction.search,
            onChanged: (q) => bloc.add(DiscoverQueryChanged(q)),
          ),
          ...switch (state.status) {
            DiscoverStatus.loading => const [
              gap,
              ElsaSkeletonListItem(),
              gap,
              ElsaSkeletonListItem(),
              gap,
              ElsaSkeletonListItem(),
            ],
            DiscoverStatus.failure => [
              gap,
              ElsaScreenState(
                kind: ElsaScreenStateKind.error,
                icon: ElsaIcons.x,
                title: s.discoverError,
                message: s.feedErrorMessage,
                actionLabel: s.retry,
                onAction: () => bloc.add(const DiscoverRetried()),
              ),
            ],
            DiscoverStatus.ready when state.athletes.isEmpty => [
              gap,
              ElsaScreenState(
                kind: ElsaScreenStateKind.empty,
                icon: ElsaIcons.usersThree,
                title: state.searching
                    ? s.discoverEmptyTitle
                    : s.discoverNoneTitle,
                message: state.searching
                    ? s.discoverEmptyBody
                    : s.discoverNoneBody,
              ),
            ],
            DiscoverStatus.ready => [
              for (final a in state.athletes) ...[gap, _row(context, a)],
            ],
          },
        ],
      ),
    );
  }

  Widget _row(BuildContext context, Athlete a) {
    final s = context.strings;
    return ElsaAthleteRow(
      name: a.name,
      detail: athleteDetail(s, a),
      image: photoOf(a.photoUrl),
      onTap: () => openAthlete(context, a.id),
      action: ElsaFollowButton(
        label: a.isFollowing ? s.followingLabel : s.follow,
        semanticLabel: a.isFollowing
            ? s.followingPerson(a.name)
            : s.followPerson(a.name),
        following: a.isFollowing,
        onPressed: () => toggleFollow(context, a),
      ),
    );
  }
}
