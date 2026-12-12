import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/athlete.dart';
import '../bloc/athlete/athlete_bloc.dart';
import '../bloc/post_actions/post_actions_bloc.dart';
import '../bloc/post_list/post_list_bloc.dart';
import '../widgets/post_list_sliver.dart';
import '../widgets/social_dialogs.dart';
import '../widgets/social_texts.dart';

/// Perfil público de otra persona (propuesto, con las piezas de FEED-011 y
/// FEED-002). Cualquiera ve nombre, conteos y «Seguir»; en un perfil «solo
/// seguidores», las actividades solo quien lo sigue.
class AthletePage extends StatelessWidget {
  const AthletePage({super.key, required this.args});

  final AthleteArgs args;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => sl<AthleteBloc>()..add(AthleteStarted(args.athleteId)),
      ),
      BlocProvider(
        create: (_) =>
            sl<AthletePostsBloc>(param1: args.athleteId)
              ..add(const PostListStarted()),
      ),
      BlocProvider.value(value: sl<PostActionsBloc>()),
    ],
    child: const _AthleteView(),
  );
}

class _AthleteView extends StatelessWidget {
  const _AthleteView();

  Future<void> _menu(
    BuildContext context,
    BuildContext anchor,
    Athlete a,
  ) async {
    final block = await showElsaContextMenu<bool>(
      context: context,
      anchor: anchor,
      items: [
        ElsaContextMenuItem(
          value: true,
          label: context.strings.blockPerson(a.name),
        ),
      ],
    );
    if (block == true && context.mounted) {
      await confirmBlock(context, a.id, a.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<AthleteBloc>();
    return BlocConsumer<AthleteBloc, AthleteState>(
      listenWhen: (a, b) => !a.closed && b.closed,
      // Bloqueada: fuera de su perfil.
      listener: (context, _) {
        final route = ModalRoute.of(context);
        if (route != null && route.isActive) {
          Navigator.of(context).popUntil((r) => r == route);
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final athlete = state.athlete;
        final ready = state.status == AthleteStatus.ready && athlete != null;
        return ElsaPageScaffold(
          title: s.athleteTitle,
          scrollable: false,
          trailing: ready
              ? Builder(
                  builder: (anchor) => ElsaIconButton(
                    icon: ElsaIcons.dotsThreeOutline,
                    semanticLabel: s.moreOptions,
                    onPressed: () => _menu(context, anchor, athlete),
                  ),
                )
              : null,
          body: switch (state.status) {
            AthleteStatus.loading => const SingleChildScrollView(
              padding: ElsaPageScaffold.contentPadding,
              child: Column(
                children: [
                  ElsaSkeletonListItem(),
                  SizedBox(height: ElsaSpace.space4),
                  ElsaSkeletonListItem(),
                ],
              ),
            ),
            AthleteStatus.failure => SingleChildScrollView(
              child: ElsaScreenState(
                kind: ElsaScreenStateKind.error,
                icon: ElsaIcons.x,
                title: s.athleteError,
                message: s.feedErrorMessage,
                actionLabel: s.retry,
                onAction: () {
                  bloc.add(AthleteStarted(state.athleteId));
                  context.read<AthletePostsBloc>().add(const PostListRetried());
                },
              ),
            ),
            AthleteStatus.unavailable => SingleChildScrollView(
              child: ElsaScreenState(
                kind: ElsaScreenStateKind.empty,
                title: s.athleteGoneTitle,
                message: s.athleteGoneBody,
              ),
            ),
            AthleteStatus.ready => CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: ElsaPageScaffold.contentPadding,
                  sliver: SliverToBoxAdapter(child: _Header(athlete!)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    ElsaSpace.space4,
                    0,
                    ElsaSpace.space4,
                    ElsaSpace.space6,
                  ),
                  sliver: athlete.canSeePosts
                      ? PostListSliver<AthletePostsBloc>(
                          authorTappable: false,
                          empty: (_) => ElsaScreenState(
                            kind: ElsaScreenStateKind.empty,
                            title: s.athleteNoPosts,
                            message: s.athleteNoPostsBody,
                          ),
                        )
                      : SliverToBoxAdapter(
                          child: ElsaScreenState(
                            kind: ElsaScreenStateKind.noPermission,
                            title: s.athletePrivateTitle,
                            message: s.athletePrivateBody(athlete.name),
                          ),
                        ),
                ),
              ],
            ),
          },
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.athlete);

  final Athlete athlete;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaAthleteRow(
          name: athlete.name,
          detail: athleteDetail(s, athlete),
          image: photoOf(athlete.photoUrl),
        ),
        const SizedBox(height: ElsaSpace.space4),
        Wrap(
          spacing: ElsaSpace.space6,
          runSpacing: ElsaSpace.space3,
          children: [
            ElsaMetric(
              label: s.profileFollowing,
              value: s.profileCount(athlete.following),
            ),
            ElsaMetric(
              label: s.profileFollowers,
              value: s.profileCount(athlete.followers),
            ),
          ],
        ),
        const SizedBox(height: ElsaSpace.space4),
        ElsaFollowButton(
          label: athlete.isFollowing ? s.followingLabel : s.follow,
          semanticLabel: athlete.isFollowing
              ? s.followingPerson(athlete.name)
              : s.followPerson(athlete.name),
          following: athlete.isFollowing,
          expand: true,
          onPressed: () => toggleFollow(context, athlete),
        ),
      ],
    );
  }
}
