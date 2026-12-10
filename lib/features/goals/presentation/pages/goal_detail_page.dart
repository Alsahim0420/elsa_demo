import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/ranking.dart';
import '../bloc/goal_detail/goal_detail_bloc.dart';
import '../widgets/goals_page_scaffold.dart';
import '../widgets/goals_texts.dart';

/// `OBJ-005/001 · Detalle del objetivo` con `OBJ-008 · Ranking`.
/// «Unirse al Objetivo» avisa antes si reemplaza el plan actual
/// (`OBJ-007`) y luego abre los datos del plan de carrera.
class GoalDetailPage extends StatelessWidget {
  const GoalDetailPage({super.key, required this.args, this.onToggleTheme});

  final GoalArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<GoalDetailBloc>()..add(GoalDetailStarted(args.goalId)),
    child: _GoalDetailView(onToggleTheme: onToggleTheme),
  );
}

class _GoalDetailView extends StatelessWidget {
  const _GoalDetailView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  Future<void> _confirmReplace(BuildContext context, String plan) async {
    final bloc = context.read<GoalDetailBloc>();
    final ok = await showElsaModal<bool>(
      context: context,
      builder: (_) => ReplacePlanSheet(planName: plan),
    );
    bloc.add(
      ok ?? false
          ? const GoalDetailJoinConfirmed()
          : const GoalDetailJoinCancelled(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<GoalDetailBloc>();
    return BlocConsumer<GoalDetailBloc, GoalDetailState>(
      listenWhen: (a, b) => a.join != b.join,
      listener: (context, state) {
        if (state.join == GoalJoinStatus.confirming) {
          _confirmReplace(context, state.currentPlan!.name);
        } else if (state.join == GoalJoinStatus.joined) {
          Navigator.of(context).pushNamed(
            AppRoutes.racePlanSetup,
            arguments: RacePlanArgs(state.goalId),
          );
        }
      },
      builder: (context, state) {
        final goal = state.goal;
        final failure = s.goalFailure(state.failure);
        return GoalsPageScaffold(
          title: goal?.name ?? '',
          onToggleTheme: onToggleTheme,
          body: switch (state.status) {
            GoalDetailStatus.loading => const GoalsLoadingView(),
            GoalDetailStatus.failure => GoalsErrorView(
              message: failure ?? s.goalsLoadFailed,
              onRetry: () => bloc.add(GoalDetailStarted(state.goalId)),
            ),
            GoalDetailStatus.ready => _GoalBody(state: state),
          },
          actions: [
            if (goal != null && state.tab == GoalDetailTab.info)
              ElsaButton(
                label: goal.joined ? s.buildRacePlan : s.joinGoal,
                expand: true,
                loading: state.isJoining,
                onPressed: state.isJoining
                    ? null
                    : goal.joined
                    ? () => Navigator.of(context).pushNamed(
                        AppRoutes.racePlanSetup,
                        arguments: RacePlanArgs(goal.id),
                      )
                    : () => bloc.add(const GoalDetailJoinPressed()),
              ),
          ],
        );
      },
    );
  }
}

class _GoalBody extends StatelessWidget {
  const _GoalBody({required this.state});

  final GoalDetailState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<GoalDetailBloc>();
    final goal = state.goal!;
    final failure = s.goalFailure(state.failure);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ElsaBadge(
              label: s.originBadge(goal),
              status: goal.origin == GoalOrigin.official
                  ? ElsaStatus.info
                  : ElsaStatus.warning,
            ),
            const SizedBox(width: ElsaSpace.space2),
            Expanded(
              child: Text(
                s.proposedByOf(goal),
                style: t.bodySm.copyWith(color: c.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: ElsaSpace.space4),
        ElsaSegmented<GoalDetailTab>(
          semanticLabel: s.goalTabsLabel,
          options: {
            GoalDetailTab.info: s.tabInfo,
            GoalDetailTab.ranking: s.tabRanking,
          },
          selected: state.tab,
          onChanged: (tab) => bloc.add(GoalDetailTabChanged(tab)),
        ),
        const SizedBox(height: ElsaSpace.space4),
        if (state.tab == GoalDetailTab.info) ...[
          ElsaListGroup(
            rows: [
              ElsaListRow(label: s.goalDate, value: s.dayMonth(goal.date)),
              ElsaListRow(label: s.goalPlace, value: goal.city),
              ElsaListRow(
                label: s.goalDistanceLabel,
                value: s.distanceOf(goal),
              ),
            ],
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaListGroup(
            rows: [
              ElsaListRow(
                label: s.goalElevation,
                value: goal.elevationGainM == null
                    ? s.noData
                    : s.meters(goal.elevationGainM!.toDouble()),
              ),
              ElsaListRow(
                label: s.goalDaysLeft,
                value: s.days(state.daysLeft ?? 0),
              ),
            ],
          ),
        ] else
          _RankingView(state: state),
        if (failure != null) ...[
          const SizedBox(height: ElsaSpace.space4),
          ElsaNotice(kind: ElsaNoticeKind.danger, message: failure),
        ],
      ],
    );
  }
}

/// `OBJ-008 · Ranking`: lleno, vacío o con las estadísticas apagadas.
class _RankingView extends StatelessWidget {
  const _RankingView({required this.state});

  final GoalDetailState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<GoalDetailBloc>();
    final ranking = state.ranking;

    String value(RankingEntry e) => state.metric == RankingMetric.distance
        ? s.km(e.value)
        : s.meters(e.value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.rankingSubtitle,
          style: t.bodySm.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: ElsaSpace.space3),
        ElsaSegmented<RankingMetric>(
          semanticLabel: s.rankingMetricLabel,
          options: {
            RankingMetric.distance: s.metricDistance,
            RankingMetric.elevation: s.metricElevation,
          },
          selected: state.metric,
          onChanged: (m) => bloc.add(GoalDetailMetricChanged(m)),
        ),
        const SizedBox(height: ElsaSpace.space4),
        switch (state.rankingStatus) {
          RankingStatus.idle ||
          RankingStatus.loading => const GoalsLoadingView(),
          RankingStatus.failure => GoalsErrorView(
            message: s.goalsLoadFailed,
            onRetry: () => bloc.add(GoalDetailMetricChanged(state.metric)),
          ),
          RankingStatus.ready when ranking == null || ranking.isEmpty =>
            ElsaScreenState(
              kind: ElsaScreenStateKind.empty,
              title: s.rankingEmptyTitle,
              message: s.rankingEmpty,
            ),
          RankingStatus.ready => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (ranking!.statsHidden) ...[
                ElsaNotice(
                  kind: ElsaNoticeKind.info,
                  message: s.rankingStatsHidden,
                ),
                const SizedBox(height: ElsaSpace.space4),
              ],
              ElsaListGroup(
                rows: [
                  for (final e in ranking.entries)
                    ElsaListRow(
                      label: s.rankingRow(e.position, e.name ?? s.you),
                      value: value(e),
                    ),
                ],
              ),
            ],
          ),
        },
      ],
    );
  }
}

/// `OBJ-007 · Aviso de reemplazo`. Devuelve `true` con «Reemplazar y
/// seguir».
class ReplacePlanSheet extends StatelessWidget {
  const ReplacePlanSheet({super.key, required this.planName});

  final String planName;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final nav = Navigator.of(context);
    return ElsaModal(
      overline: planName.toUpperCase(),
      title: s.replaceTitle,
      message: s.replaceMessage(planName),
      closeLabel: s.close,
      onClose: () => nav.pop(false),
      body: Text(
        s.replaceNote,
        style: t.bodySm.copyWith(color: c.textSecondary),
      ),
      actions: [
        ElsaButton(
          label: s.replaceConfirm,
          expand: true,
          onPressed: () => nav.pop(true),
        ),
        ElsaButton(
          label: s.cancel,
          variant: ElsaButtonVariant.outlineNeutral,
          expand: true,
          onPressed: () => nav.pop(false),
        ),
      ],
    );
  }
}
