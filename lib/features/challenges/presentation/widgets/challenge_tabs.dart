import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/presentation/widgets/club_rows.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/presentation/widgets/pro_sheets.dart';
import '../../domain/entities/challenge.dart';
import '../../domain/entities/challenge_ranking.dart';
import '../bloc/challenge_actions/challenge_actions_bloc.dart';
import '../bloc/challenge_detail/challenge_detail_bloc.dart';
import '../bloc/challenge_ranking/challenge_ranking_bloc.dart';
import 'challenge_sheets.dart';
import 'challenge_texts.dart';

/// Pestaña «Ranking» (RET-009), como sliver.
class ChallengeRankingTab extends StatelessWidget {
  const ChallengeRankingTab({super.key, required this.challenge});

  final Challenge challenge;

  Future<void> _upgrade(BuildContext context) async {
    final bloc = context.read<ChallengeRankingBloc>();
    if (await requestPro(context, ProFeature.fullRanking) && !bloc.isClosed) {
      bloc.add(const ChallengeRankingUnlocked());
    }
  }

  Widget _row(
    BuildContext context,
    RankingRow r, {
    bool first = false,
    bool last = false,
  }) {
    final s = context.strings;
    final person = r.person;
    return ElsaRankingRow(
      position: r.position,
      name: rankingName(s, r),
      value: challengeScore(s, challenge, r.score),
      mine: r.isMe,
      first: first,
      last: last,
      onTap: person == null || r.isMe
          ? null
          : () => Navigator.of(
              context,
            ).pushNamed(AppRoutes.athlete, arguments: AthleteArgs(person.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final bloc = context.read<ChallengeRankingBloc>();
    final state = context.watch<ChallengeRankingBloc>().state;
    Widget box(Widget child) => SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(bottom: ElsaSpace.space4),
        child: child,
      ),
    );
    switch (state.status) {
      case ChallengeRankingStatus.loading:
        return box(const ClubListSkeleton());
      case ChallengeRankingStatus.failure:
        return box(
          ClubState.error(
            title: s.challengeRankingError,
            message: s.clubsErrorBody,
            actionLabel: s.retry,
            onAction: () => bloc.add(ChallengeRankingStarted(challenge.id)),
          ),
        );
      case ChallengeRankingStatus.ready:
        break;
    }
    final rows = state.rows;
    final mine = state.mineBelow;
    if (rows.isEmpty) {
      return box(
        _EmptyLine(icon: ElsaIcons.usersThree, text: s.challengeRankingEmpty),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        // Mientras mi puesto no salga en la lista, se ve arriba.
        if (mine != null)
          box(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.challengeMyPosition, style: t.titleMd),
                const SizedBox(height: ElsaSpace.space2),
                _row(context, mine, first: true, last: true),
              ],
            ),
          ),
        SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (context, i) => Padding(
            key: ValueKey('rank-$i'),
            padding: EdgeInsets.only(
              bottom: i == rows.length - 1
                  ? ElsaSpace.space4
                  : ElsaSpace.space0_5,
            ),
            child: _row(
              context,
              rows[i],
              first: i == 0,
              last: i == rows.length - 1,
            ),
          ),
        ),
        if (state.limited)
          box(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.challengeRankingLimited,
                  style: t.bodySm.copyWith(
                    color: context.elsaColors.textSecondary,
                  ),
                ),
                const SizedBox(height: ElsaSpace.space2),
                ElsaLinkArrow(
                  label: s.challengeRankingAll,
                  onPressed: () => _upgrade(context),
                ),
              ],
            ),
          ),
        SliverToBoxAdapter(
          child: ClubListEnd(
            cursor: state.cursor,
            more: state.more,
            onMore: () => bloc.add(const ChallengeRankingMoreRequested()),
          ),
        ),
      ],
    );
  }
}

/// Vacío de una pestaña (RET-009): icono y una línea.
class _EmptyLine extends StatelessWidget {
  const _EmptyLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space6),
      child: Column(
        children: [
          Icon(icon, size: ElsaSize.iconXl, color: c.textSecondary),
          const SizedBox(height: ElsaSpace.space3),
          Text(
            text,
            textAlign: TextAlign.center,
            style: context.elsaText.bodySm.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Pestaña «Clubes» (RET-009). Penpot solo trae el vacío: la lista usa las
/// filas del ranking (propuesto). El botón sale si administro un club que
/// aún no está.
class ChallengeClubsTab extends StatelessWidget {
  const ChallengeClubsTab({super.key, required this.state});

  final ChallengeDetailState state;

  Future<void> _enroll(BuildContext context) async {
    final actions = context.read<ChallengeActionsBloc>();
    final club = await pickChallengeClub(
      context,
      title: context.strings.challengeEnrollPick,
      clubs: state.clubs.enrollable,
    );
    if (club != null) {
      actions.add(ChallengeClubEnrolled(state.challenge!, club));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = state.challenge!;
    final rows = state.clubs.rows;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(bottom: ElsaSpace.space4),
        child: switch (state.clubsStatus) {
          ChallengeClubsStatus.idle ||
          ChallengeClubsStatus.loading => const ClubListSkeleton(),
          ChallengeClubsStatus.failure => ClubState.error(
            title: s.challengeClubsError,
            message: s.clubsErrorBody,
            actionLabel: s.retry,
            onAction: () => context.read<ChallengeDetailBloc>().add(
              const ChallengeClubsRetried(),
            ),
          ),
          ChallengeClubsStatus.ready => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (rows.isEmpty)
                _EmptyLine(
                  icon: ElsaIcons.usersThree,
                  text: s.challengeClubsEmpty,
                ),
              for (final (i, r) in rows.indexed) ...[
                if (i > 0) const SizedBox(height: ElsaSpace.space0_5),
                ElsaRankingRow(
                  position: r.position,
                  name: r.club.name,
                  value: challengeScore(s, c, r.score),
                  first: i == 0,
                  last: i == rows.length - 1,
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.club,
                    arguments: ClubArgs(r.club.id, name: r.club.name),
                  ),
                ),
              ],
              if (state.clubs.enrollable.isNotEmpty) ...[
                if (rows.isNotEmpty) clubGap,
                ElsaButton(
                  label: s.challengeEnroll,
                  variant: ElsaButtonVariant.outlineBrand,
                  expand: true,
                  onPressed: () => _enroll(context),
                ),
              ],
            ],
          ),
        },
      ),
    );
  }
}

/// Pestaña «Info»: las reglas (RET-011).
class ChallengeInfoTab extends StatelessWidget {
  const ChallengeInfoTab({super.key, required this.state});

  final ChallengeDetailState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = state.challenge!;
    final score = c.goal.scoreMetric;
    final secondary = context.elsaText.bodySm.copyWith(
      color: context.elsaColors.textSecondary,
    );
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(bottom: ElsaSpace.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElsaListGroup(
              title: s.challengeRules,
              rows: [
                ElsaListRow(
                  label: s.challengeWhatCounts,
                  maxLines: 2,
                  value: c.goal.metric == ChallengeMetric.outings
                      ? s.challengeOutingsRule(c.goal.minKm ?? 0)
                      : challengeMetricLabel(s, c.goal.metric),
                ),
                ElsaListRow(
                  label: s.challengeWhichActivities,
                  maxLines: 2,
                  value: s.challengeActivities(
                    running: c.sport == GoalSport.running,
                    indoor: c.indoorCounts,
                  ),
                ),
                ElsaListRow(
                  label: s.challengeTie,
                  maxLines: 2,
                  value: s.challengeTieValue,
                ),
              ],
            ),
            for (final text in [
              s.challengePoints(
                hours: score == ChallengeMetric.time,
                meters: score == ChallengeMetric.elevation,
              ),
              s.challengeSource,
              s.challengeDatesRule,
            ]) ...[clubGap, Text(text, style: secondary)],
            clubGap,
            ElsaLinkArrow(
              label: state.syncing ? s.integrationSyncing : s.challengeSync,
              onPressed: state.syncing
                  ? null
                  : () => context.read<ChallengeDetailBloc>().add(
                      const ChallengeSyncRequested(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
