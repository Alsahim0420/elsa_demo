import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/presentation/widgets/pro_sheets.dart';
import '../../domain/entities/club_elsa.dart';
import '../bloc/club_ranking/club_ranking_bloc.dart';
import '../bloc/club_status.dart';

/// Ranking del Club (CLB-013). Freemium: 3 primeros, mi fila y «Conocer
/// Pro» (muro).
class ClubRankingPage extends StatelessWidget {
  const ClubRankingPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocProvider(
      create: (_) => sl<ClubRankingBloc>()..add(const ClubRankingStarted()),
      child: BlocBuilder<ClubRankingBloc, ClubRankingState>(
        builder: (context, state) => ElsaPageScaffold(
          title: s.clubElsaRankingTitle,
          onToggleTheme: onToggleTheme,
          body: switch (state.status) {
            ClubStatus.initial || ClubStatus.loading => const Column(
              children: [
                ElsaSkeletonListItem(),
                ElsaSkeletonListItem(),
                ElsaSkeletonListItem(),
              ],
            ),
            ClubStatus.failure => ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: s.clubElsaErrorTitle,
              message: s.clubElsaRankingError,
              actionLabel: s.retry,
              onAction: () => context.read<ClubRankingBloc>().add(
                const ClubRankingStarted(),
              ),
            ),
            ClubStatus.ready when state.isEmpty => ElsaScreenState(
              kind: ElsaScreenStateKind.empty,
              icon: ElsaIcons.trophy,
              title: s.clubElsaRankingEmptyTitle,
              message: s.clubElsaRankingEmptyMessage,
            ),
            ClubStatus.ready => _Ranking(state: state),
          },
        ),
      ),
    );
  }
}

class _Ranking extends StatelessWidget {
  const _Ranking({required this.state});

  final ClubRankingState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final me = state.me;
    Widget row(RankingEntry e, {bool first = false, bool last = false}) =>
        ElsaRankingRow(
          position: e.position,
          name: e.person.name,
          value: s.clubElsaRankingValue(e.points, e.level),
          mine: e.isMe,
          first: first,
          last: last,
        );
    final entries = state.entries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(s.clubElsaYourPosition, style: t.titleMd),
        ),
        const SizedBox(height: ElsaSpace.space2),
        if (me != null)
          ElsaCard(
            child: Row(
              children: [
                Icon(
                  ElsaIcons.trophy,
                  size: ElsaSize.iconLg,
                  color: c.textBrand,
                ),
                const SizedBox(width: ElsaSpace.space3),
                Expanded(
                  child: Text(
                    s.clubElsaPosition(me.position),
                    style: t.titleMd,
                  ),
                ),
                Text(
                  s.clubElsaRankingValue(me.points, me.level),
                  style: t.bodySm.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          )
        else
          ElsaNotice(message: s.clubElsaRankingNoMe, kind: ElsaNoticeKind.info),
        const SizedBox(height: ElsaSpace.space4),
        for (var i = 0; i < entries.length; i++)
          row(entries[i], first: i == 0, last: i == entries.length - 1),
        if (state.limited) ...[
          if (me != null && !state.meInList) ...[
            const SizedBox(height: ElsaSpace.space2),
            row(me, first: true, last: true),
          ],
          const SizedBox(height: ElsaSpace.space4),
          Text(
            s.clubElsaRankingLimited,
            style: t.bodySmMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: ElsaSpace.space3),
          ElsaButton(
            label: s.clubElsaKnowPro,
            variant: ElsaButtonVariant.outlineBrand,
            expand: true,
            onPressed: () => requestPro(context, ProFeature.fullRanking),
          ),
        ] else if (state.loadingMore)
          const ElsaListFooter.loading()
        else if (state.nextCursor != null)
          ElsaLoadMore(
            onVisible: () => context.read<ClubRankingBloc>().add(
              const ClubRankingMoreRequested(),
            ),
          ),
      ],
    );
  }
}
