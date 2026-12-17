import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club_elsa.dart';
import '../../domain/services/club_elsa_rules.dart';
import '../bloc/club_status.dart';
import '../bloc/missed_points/missed_points_bloc.dart';
import '../widgets/club_elsa_texts.dart';

/// Puntos que dejaste de ganar (CLB-014). El total sale de las filas (en
/// Penpot no cuadraba).
class MissedPointsPage extends StatelessWidget {
  const MissedPointsPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocProvider(
      create: (_) => sl<MissedPointsBloc>()..add(const MissedPointsStarted()),
      child: BlocBuilder<MissedPointsBloc, MissedPointsState>(
        builder: (context, state) => ElsaPageScaffold(
          title: s.clubElsaMissedPoints,
          onToggleTheme: onToggleTheme,
          body: switch (state.status) {
            ClubStatus.initial || ClubStatus.loading => const Column(
              children: [ElsaSkeleton(height: 80), ElsaSkeletonListItem()],
            ),
            ClubStatus.failure => ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: s.clubElsaErrorTitle,
              message: s.clubElsaLoadFailed,
              actionLabel: s.retry,
              onAction: () => context.read<MissedPointsBloc>().add(
                const MissedPointsStarted(),
              ),
            ),
            ClubStatus.ready => _Month(data: state.data!),
          },
        ),
      ),
    );
  }
}

class _Month extends StatelessWidget {
  const _Month({required this.data});

  final MissedPointsMonth data;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<MissedPointsBloc>();
    final previous = DateTime(data.month.year, data.month.month - 1);
    if (!data.closed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.clubElsaMonth(data.month), style: t.titleSection),
          const SizedBox(height: ElsaSpace.space3),
          ElsaNotice(
            message: s.clubElsaMissedPending(
              data.month,
              data.readyOn ?? MissedPointsRules.readyOn(data.month),
            ),
            kind: ElsaNoticeKind.info,
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaButton(
            label: s.clubElsaSeeMonth(previous),
            expand: true,
            onPressed: () => bloc.add(MissedPointsMonthChanged(previous)),
          ),
          const SizedBox(height: ElsaSpace.space2),
          ElsaButton(
            label: s.clubElsaSeeMyHistory,
            variant: ElsaButtonVariant.outlineNeutral,
            expand: true,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.clubPoints),
          ),
        ],
      );
    }
    final missed = MissedPointsRules.missed(data);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.clubElsaMonth(data.month), style: t.titleSection),
        const SizedBox(height: ElsaSpace.space3),
        ElsaCard(
          padding: const EdgeInsets.all(ElsaSpace.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                missed == 0
                    ? s.clubElsaMissedNone
                    : s.clubElsaMissedTotal(missed),
                style: t.titleMd,
              ),
              const SizedBox(height: ElsaSpace.space1),
              Text(
                s.clubElsaMissedEarned(MissedPointsRules.earned(data)),
                style: t.bodySm.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: ElsaSpace.space3),
        for (final ch in data.challenges)
          ElsaPointsMovementRow(
            title: ch.title,
            detail: ch.reached
                ? s.clubElsaMissedReached(ch.reachedAt)
                : s.missedProgress(ch),
            points: s.clubElsaSigned(ch.reached ? ch.points : -ch.points),
            positive: ch.reached,
            icon: ch.reached ? ElsaIcons.check : ElsaIcons.x,
          ),
        const SizedBox(height: ElsaSpace.space4),
        ElsaButton(
          label: s.clubElsaSeeMyHistory,
          variant: ElsaButtonVariant.outlineNeutral,
          expand: true,
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.clubPoints),
        ),
      ],
    );
  }
}
