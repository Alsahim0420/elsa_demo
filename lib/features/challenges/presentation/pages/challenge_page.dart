import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/presentation/bloc/club_event/club_event_bloc.dart'
    show ClubItemStatus;
import '../../../clubs/presentation/widgets/club_item_body.dart';
import '../../../clubs/presentation/widgets/club_rows.dart';
import '../../domain/entities/challenge.dart';
import '../../domain/services/challenge_pace.dart';
import '../../domain/services/challenge_period.dart';
import '../../domain/services/challenge_permissions.dart';
import '../bloc/challenge_actions/challenge_actions_bloc.dart';
import '../bloc/challenge_detail/challenge_detail_bloc.dart';
import '../bloc/challenge_ranking/challenge_ranking_bloc.dart';
import '../widgets/challenge_actions.dart';
import '../widgets/challenge_tabs.dart';
import '../widgets/challenge_texts.dart';

/// Detalle de un reto: el de ELSA con pestañas (RET-009 y 011 a 013) y el
/// de un club con barras (RET-010 y 014).
class ChallengePage extends StatelessWidget {
  const ChallengePage({super.key, required this.args, this.onToggleTheme});

  final ChallengeArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            sl<ChallengeDetailBloc>()
              ..add(ChallengeDetailStarted(args.challengeId, tab: args.tab)),
      ),
      // Solo pide el ranking cuando se abre su pestaña.
      BlocProvider(
        create: (_) =>
            sl<ChallengeRankingBloc>()
              ..add(ChallengeRankingStarted(args.challengeId)),
      ),
      BlocProvider.value(value: sl<ChallengeActionsBloc>()),
    ],
    child: _ChallengeView(id: args.challengeId, onToggleTheme: onToggleTheme),
  );
}

enum _MenuOption { edit, close }

class _ChallengeView extends StatelessWidget {
  const _ChallengeView({required this.id, this.onToggleTheme});

  final String id;
  final VoidCallback? onToggleTheme;

  Future<void> _menu(
    BuildContext context,
    BuildContext anchor,
    ChallengeDetailState state,
  ) async {
    final s = context.strings;
    final c = state.challenge!;
    final choice = await showElsaContextMenu<_MenuOption>(
      context: context,
      anchor: anchor,
      items: [
        ElsaContextMenuItem(value: _MenuOption.edit, label: s.challengeEdit),
        ElsaContextMenuItem(value: _MenuOption.close, label: s.challengeClose),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case _MenuOption.edit:
        await Navigator.of(context).pushNamed(
          AppRoutes.challengeForm,
          arguments: ChallengeFormArgs(c.club!.id, editing: c),
        );
      case _MenuOption.close:
        await confirmCloseChallenge(context, c, state.club);
    }
  }

  void _onSynced(BuildContext context, ChallengeDetailState state) {
    final s = context.strings;
    switch (state.syncResult!) {
      case ChallengeSyncResult.notConnected:
        Navigator.of(context).pushNamed(AppRoutes.integrations);
      case ChallengeSyncResult.failed:
        showElsaToast(
          context,
          message: s.challengeSyncFailed,
          status: ElsaStatus.danger,
        );
      case ChallengeSyncResult.done:
        showElsaToast(
          context,
          message: state.syncAdded == 0
              ? s.challengeSyncUpToDate
              : s.challengeSynced(state.syncAdded),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocConsumer<ChallengeDetailBloc, ChallengeDetailState>(
      listenWhen: (a, b) => a.syncId != b.syncId,
      listener: _onSynced,
      builder: (context, state) {
        final c = state.challenge;
        final ready = state.status == ClubItemStatus.ready && c != null;
        final now = DateTime.now();
        final manage =
            ready && ChallengePermissions.canManage(c, now, club: state.club);
        final canJoin =
            ready &&
            ChallengePermissions.joinBlock(c, now, club: state.club) == null;
        return ElsaPageScaffold(
          title: c == null || c.club != null
              ? s.clubChallengeTitle
              : challengeName(s, c),
          scrollable: false,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (manage)
                Builder(
                  builder: (anchor) => ElsaIconButton(
                    icon: ElsaIcons.dotsThreeOutline,
                    semanticLabel: s.moreOptions,
                    onPressed: () => _menu(context, anchor, state),
                  ),
                ),
              if (onToggleTheme != null)
                ElsaThemeToggle(onPressed: onToggleTheme!),
            ],
          ),
          // Siempre a la vista: el ranking puede ser largo.
          actions: [
            if (canJoin)
              ElsaButton(
                label: s.clubParticipate,
                expand: true,
                onPressed: () => context.read<ChallengeActionsBloc>().add(
                  ChallengeJoinRequested(c, club: state.club),
                ),
              ),
          ],
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: ElsaPageScaffold.contentPadding.copyWith(bottom: 0),
                sliver: SliverToBoxAdapter(
                  child: ClubItemBody(
                    status: state.status,
                    onRetry: () => context.read<ChallengeDetailBloc>().add(
                      ChallengeDetailStarted(id),
                    ),
                    builder: (_) => c!.club == null
                        ? _ElsaSummary(state: state, now: now)
                        : _ClubSummary(challenge: c, now: now),
                  ),
                ),
              ),
              if (ready) ...[
                if (c.club == null)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ElsaSpace.space4,
                    ),
                    sliver: switch (state.tab) {
                      ChallengeTab.ranking => ChallengeRankingTab(challenge: c),
                      ChallengeTab.clubs => ChallengeClubsTab(state: state),
                      ChallengeTab.info => ChallengeInfoTab(state: state),
                    },
                  ),
                SliverPadding(
                  padding: ElsaPageScaffold.contentPadding.copyWith(top: 0),
                  sliver: SliverToBoxAdapter(
                    child: _Footer(state: state, now: now),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

Widget _title(BuildContext context, Challenge c) => Semantics(
  header: true,
  child: Text(
    challengeName(context.strings, c),
    style: context.elsaText.titleSection,
  ),
);

Widget _secondary(BuildContext context, String text) => Text(
  text,
  style: context.elsaText.bodySm.copyWith(
    color: context.elsaColors.textSecondary,
  ),
);

/// Avisos según el estado. «Reto finalizado el…» y «Solo lectura…» son de
/// Penpot (fila 8); los demás, propuestos.
List<Widget> _notices(
  BuildContext context,
  Challenge c,
  DateTime now, {
  JoinBlock? block,
}) {
  final s = context.strings;
  final phase = c.phase(now);
  final (String? text, ElsaNoticeKind kind) = switch (phase) {
    ChallengePhase.finished => (
      '${s.challengeFinishedOn(c.end)}. ${s.challengeReadOnly}',
      ElsaNoticeKind.info,
    ),
    ChallengePhase.closed => (
      '${s.challengeClosedOn(c.closedAt!)}. ${s.challengeReadOnly}',
      ElsaNoticeKind.info,
    ),
    _ when block == JoinBlock.full => (
      s.challengeFullNotice,
      ElsaNoticeKind.warning,
    ),
    _ when block == JoinBlock.membersOnly => (
      s.challengeMembersOnly,
      ElsaNoticeKind.info,
    ),
    ChallengePhase.upcoming => (
      s.challengeUpcoming(c.start),
      ElsaNoticeKind.info,
    ),
    _ => (null, ElsaNoticeKind.info),
  };
  return [
    if (text != null) ...[ElsaNotice(message: text, kind: kind), clubGap],
  ];
}

/// Cabecera de un reto de ELSA (RET-012 y 013).
class _ElsaSummary extends StatelessWidget {
  const _ElsaSummary({required this.state, required this.now});

  final ChallengeDetailState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = state.challenge!;
    final over = c.isOver(now);
    final capacity = c.capacity;
    final pace = ChallengePace.of(c, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(context, c),
        clubGap,
        ..._notices(
          context,
          c,
          now,
          block: ChallengePermissions.joinBlock(c, now),
        ),
        ElsaListGroup(
          rows: [
            ElsaListRow(
              label: s.clubChallengeGoal,
              value: challengeAmount(s, c, c.goal.amount),
            ),
            ElsaListRow(
              label: s.clubChallengeDates,
              value: s.clubDateRange(c.start, c.end),
            ),
            ElsaListRow(
              label: s.challengeParticipants,
              value: capacity == null
                  ? s.challengePeople(c.participants)
                  : s.challengePeopleOf(c.participants, capacity),
            ),
          ],
        ),
        clubGap,
        ElsaListGroup(
          rows: [
            ElsaListRow(
              label: s.challengeLeft,
              value: over
                  ? s.challengeZeroDays()
                  : c.phase(now) == ChallengePhase.upcoming
                  ? s.challengeStartsIn(c.daysToStart(now))
                  : s.challengeEndsIn(c.daysLeft(now)),
            ),
          ],
        ),
        clubGap,
        ElsaProgressBar(
          value: c.elapsed(now),
          label: s.clubChallengeElapsed,
          muted: true,
        ),
        clubGap,
        if (pace != null) ...[
          Semantics(
            header: true,
            child: Text(s.challengePaceTitle, style: context.elsaText.titleMd),
          ),
          const SizedBox(height: ElsaSpace.space2),
          ElsaPaceLine(
            text: pace.everyDays != null
                ? s.challengeNeedEvery(pace.everyDays!)
                : s.challengeNeedPerDay(challengeAmount(s, c, pace.perDay!)),
            signal: pace.demanding ? null : s.challengeReachable,
          ),
          clubGap,
          if (pace.demanding) ...[
            ElsaNotice(
              message: s.challengeDemanding,
              kind: ElsaNoticeKind.warning,
            ),
            clubGap,
          ],
        ],
        if (c.joined) ...[
          ElsaProgressBar(
            value: c.fraction,
            label: s.challengeMyProgress,
            valueLabel: challengeProgressLabel(s, c),
          ),
          clubGap,
          if (c.isReached) ...[_ReachedLine(challenge: c), clubGap],
          if (!over && c.participants <= 1 && c.progress.score == 0) ...[
            _secondary(context, s.challengeBeFirst),
            clubGap,
          ],
        ],
        if (over) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ElsaBadge(
              label: challengeStatus(s, c, now),
              status: ElsaStatus.info,
            ),
          ),
          clubGap,
        ],
        ElsaSegmented<ChallengeTab>(
          options: {
            ChallengeTab.ranking: s.challengeRanking,
            ChallengeTab.clubs: s.challengeClubs,
            ChallengeTab.info: s.challengeInfo,
          },
          selected: state.tab,
          semanticLabel: s.challengeTabs,
          onChanged: (t) =>
              context.read<ChallengeDetailBloc>().add(ChallengeTabSelected(t)),
        ),
        clubGap,
      ],
    );
  }
}

/// «Meta cumplida» y compartir (propuesto).
class _ReachedLine extends StatelessWidget {
  const _ReachedLine({required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: ElsaSpace.space2,
      runSpacing: ElsaSpace.space2,
      children: [
        ElsaBadge(label: s.challengeReachedBadge, status: ElsaStatus.success),
        ElsaLinkArrow(
          label: s.challengeShare,
          onPressed: () => shareChallenge(context, challenge),
        ),
      ],
    );
  }
}

/// Reto de un club (RET-010 y 014).
class _ClubSummary extends StatelessWidget {
  const _ClubSummary({required this.challenge, required this.now});

  final Challenge challenge;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = challenge;
    final over = c.isOver(now);
    final group = c.groupGoal;
    final club = context.read<ChallengeDetailBloc>().state.club;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(context, c),
        clubGap,
        if (c.description.isNotEmpty) ...[
          _secondary(context, c.description),
          clubGap,
        ],
        ElsaListGroup(
          rows: [
            ElsaListRow(
              label: s.clubChallengeDates,
              value: s.clubDateRange(c.start, c.end),
            ),
            ElsaListRow(
              label: s.clubChallengeGoal,
              value: s.clubGoalDetail(
                challengeMetricLabel(s, c.goal.metric),
                challengeAmount(s, c, c.goal.amount),
              ),
            ),
            ElsaListRow(
              label: s.clubChallengeLeft,
              value: s.clubDaysLeft(c.daysLeft(now), over: over),
            ),
          ],
        ),
        clubGap,
        ElsaProgressBar(
          value: c.elapsed(now),
          label: s.clubChallengeElapsed,
          muted: true,
        ),
        clubGap,
        if (c.joined) ...[
          ElsaProgressBar(
            value: c.fraction,
            label: s.clubChallengeMine,
            valueLabel: challengeProgressLabel(s, c),
          ),
          clubGap,
          if (c.isReached) ...[_ReachedLine(challenge: c), clubGap],
        ],
        if (group != null) ...[
          ElsaProgressBar(
            value: c.groupFraction,
            label: s.clubChallengeGroup,
            valueLabel: s.challengeProgressOf(
              c.groupProgress,
              challengeAmount(s, c, group),
            ),
          ),
          clubGap,
        ],
        if (over)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ElsaBadge(
              label: c.closedAt == null
                  ? s.clubFinished
                  : s.challengeClosedBadge,
              status: ElsaStatus.info,
            ),
          )
        else
          ..._notices(
            context,
            c,
            now,
            block: ChallengePermissions.joinBlock(c, now, club: club),
          ),
      ],
    );
  }
}

/// «Participando» y «Salir del Reto» (RET-013).
class _Footer extends StatelessWidget {
  const _Footer({required this.state, required this.now});

  final ChallengeDetailState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = state.challenge!;
    if (!ChallengePermissions.canLeave(c, now)) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaStatusBox(label: s.challengeJoined),
        const SizedBox(height: ElsaSpace.space2),
        ElsaButton(
          label: s.challengeLeave,
          variant: ElsaButtonVariant.text,
          expand: true,
          onPressed: () => confirmLeaveChallenge(context, c),
        ),
      ],
    );
  }
}
