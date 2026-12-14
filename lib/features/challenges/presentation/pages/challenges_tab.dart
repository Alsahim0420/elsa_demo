import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/domain/entities/club.dart';
import '../../../clubs/presentation/bloc/my_clubs/my_clubs_bloc.dart';
import '../../../clubs/presentation/widgets/club_rows.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../domain/entities/challenge.dart';
import '../../domain/entities/challenge_query.dart';
import '../../domain/services/challenge_permissions.dart';
import '../bloc/challenge_list/challenge_list_bloc.dart';
import '../widgets/challenge_sheets.dart';
import '../widgets/challenge_texts.dart';

/// Comunidad · Retos (RET-007 y 008).
class ChallengesTab extends StatelessWidget {
  const ChallengesTab({super.key});

  Future<void> _refresh(ChallengeListBloc bloc) {
    final done = bloc.stream
        .firstWhere((s) => s.refreshing)
        .then((_) => bloc.stream.firstWhere((s) => !s.refreshing));
    bloc.add(const ChallengeListRefreshed());
    return done;
  }

  Future<void> _create(BuildContext context) async {
    final club = await pickChallengeClub(
      context,
      title: context.strings.challengePickClub,
      clubs: _managed(context.read<MyClubsBloc>().state),
    );
    if (club == null || !context.mounted) return;
    await Navigator.of(
      context,
    ).pushNamed(AppRoutes.challengeForm, arguments: ChallengeFormArgs(club.id));
  }

  static List<Club> _managed(MyClubsState s) => [
    ...s.mine.where(ChallengePermissions.canCreate),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ChallengeListBloc>();
    final state = context.watch<ChallengeListBloc>().state;
    final now = DateTime.now();
    final items = state.visible(now);
    // Solo quien administra un club crea retos.
    final canCreate = context.select<MyClubsBloc, bool>(
      (b) => _managed(b.state).isNotEmpty,
    );
    Widget create() => Align(
      child: ElsaLinkArrow(
        label: s.clubCreateChallenge,
        onPressed: () => _create(context),
      ),
    );

    return BlocListener<ChallengeListBloc, ChallengeListState>(
      listenWhen: (a, b) => a.refreshFailedId != b.refreshFailedId,
      listener: (context, _) => showElsaToast(
        context,
        message: s.feedRefreshFailed,
        status: ElsaStatus.danger,
      ),
      child: ElsaRefresh(
        onRefresh: () => _refresh(bloc),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _Filters(state: state)),
            SliverPadding(
              padding: ElsaPageScaffold.contentPadding,
              sliver: switch (state.status) {
                ChallengeListStatus.loading => const SliverToBoxAdapter(
                  child: ClubListSkeleton(),
                ),
                ChallengeListStatus.failure => SliverToBoxAdapter(
                  child: ClubState.error(
                    title: s.challengeListError,
                    message: s.clubsErrorBody,
                    actionLabel: s.retry,
                    onAction: () => bloc.add(const ChallengeListStarted()),
                  ),
                ),
                ChallengeListStatus.ready
                    when items.isEmpty && state.cursor == null =>
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Empty(filter: state.filter),
                        if (canCreate) ...[clubGap, create()],
                      ],
                    ),
                  ),
                ChallengeListStatus.ready => SliverList.builder(
                  itemCount: items.length + 1,
                  itemBuilder: (_, i) => i < items.length
                      ? Padding(
                          key: ValueKey(items[i].id),
                          padding: const EdgeInsets.only(
                            bottom: ElsaSpace.space4,
                          ),
                          child: ChallengeRow(challenge: items[i], now: now),
                        )
                      : Column(
                          children: [
                            ClubListEnd(
                              cursor: state.cursor,
                              more: state.more,
                              onMore: () =>
                                  bloc.add(const ChallengeMoreRequested()),
                            ),
                            // Penpot solo lo dibuja en el vacío.
                            if (canCreate && state.cursor == null) create(),
                          ],
                        ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de un reto (RET-007).
class ChallengeRow extends StatelessWidget {
  const ChallengeRow({super.key, required this.challenge, required this.now});

  final Challenge challenge;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ElsaMediaListItem(
      title: challengeName(s, challenge),
      date: challengeCardDetail(s, challenge, now),
      image: challengeImage(challenge),
      onTap: () => Navigator.of(
        context,
      ).pushNamed(AppRoutes.challenge, arguments: ChallengeArgs(challenge.id)),
    );
  }
}

/// Dos filas de chips. La segunda se desliza.
class _Filters extends StatelessWidget {
  const _Filters({required this.state});

  final ChallengeListState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ChallengeListBloc>();
    final f = state.filter;
    void apply(ChallengeFilter x) => bloc.add(ChallengeFilterChanged(x));

    Future<void> sport() async {
      final v = await pickChallengeOptions<GoalSport>(
        context,
        title: s.challengeSport,
        selected: f.sports,
        options: {
          for (final x in GoalSport.values)
            x: s.challengeSportOption(
              challengeSportLabel(s, x),
              state.sportCounts[x] ?? 0,
            ),
        },
      );
      if (v != null) apply(f.copyWith(sports: v));
    }

    Future<void> metric() async {
      final v = await pickChallengeOptions<ChallengeMetric>(
        context,
        title: s.challengeMetricFilter,
        selected: f.metrics,
        options: {
          for (final x in ChallengeMetric.values) x: challengeMetricLabel(s, x),
        },
      );
      if (v != null) apply(f.copyWith(metrics: v));
    }

    Future<void> sort() async {
      final v = await pickChallengeSort(context, f.sort);
      if (v != null && v != f.sort) apply(f.copyWith(sort: v));
    }

    ElsaChip view(ChallengeView v, String label) => ElsaChip(
      label: label,
      selected: f.view == v,
      onSelected: (on) => apply(f.copyWith(view: () => on ? v : null)),
    );

    Widget row(List<Widget> chips) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
      child: Row(
        children: [
          for (final (i, chip) in chips.indexed) ...[
            if (i > 0) const SizedBox(width: ElsaSpace.space2),
            chip,
          ],
        ],
      ),
    );

    return Semantics(
      container: true,
      label: s.challengeFilters,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: ElsaSpace.space4),
          row([
            ElsaChip(
              label: s.challengeFilterCount(s.challengeSport, f.sports.length),
              selected: f.sports.isNotEmpty,
              onSelected: (_) => sport(),
            ),
            ElsaChip(
              label: s.challengeSort,
              selected: f.sort != ChallengeSort.forYou,
              onSelected: (_) => sort(),
            ),
          ]),
          const SizedBox(height: ElsaSpace.space2),
          row([
            view(ChallengeView.mine, s.challengeMine),
            view(ChallengeView.available, s.challengeAvailable),
            view(ChallengeView.finished, s.challengeFinishedFilter),
            ElsaChip(
              label: s.challengeFilterCount(
                s.challengeMetricFilter,
                f.metrics.length,
              ),
              selected: f.metrics.isNotEmpty,
              onSelected: (_) => metric(),
            ),
          ]),
        ],
      ),
    );
  }
}

/// Vacío por deporte (RET-007), por filtros, sin retos míos y sin retos.
class _Empty extends StatelessWidget {
  const _Empty({required this.filter});

  final ChallengeFilter filter;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ChallengeListBloc>();
    final f = filter;
    final onlyMine =
        f.view == ChallengeView.mine && f.sports.isEmpty && f.metrics.isEmpty;
    final (title, body, action) = onlyMine
        ? (
            s.challengeEmptyMine,
            s.challengeEmptyMineBody,
            s.challengeSeeAvailable,
          )
        : f.isActive
        ? (
            f.sports.length == 1
                ? s.challengeEmptySport(challengeSportLabel(s, f.sports.single))
                : s.challengeEmpty,
            s.challengeEmptyFilters,
            s.challengeClearFilters,
          )
        : (s.challengeEmpty, s.challengeEmptyBody, null);
    return ClubState.empty(
      icon: ElsaIcons.flagBanner,
      title: title,
      message: body,
      actionLabel: action,
      onAction: () => bloc.add(
        ChallengeFilterChanged(
          ChallengeFilter(
            view: onlyMine ? ChallengeView.available : null,
            sort: f.sort,
          ),
        ),
      ),
    );
  }
}
