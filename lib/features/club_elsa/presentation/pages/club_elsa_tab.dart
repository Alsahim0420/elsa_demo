import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/presentation/widgets/pro_sheets.dart';
import '../../domain/entities/club_elsa.dart';
import '../../domain/services/club_elsa_rules.dart';
import '../bloc/club_balance/club_balance_bloc.dart';
import '../bloc/club_status.dart';
import '../widgets/club_elsa_texts.dart';

/// Pestaña Club ELSA (CLB-011): saldo, nivel, beneficios y enlaces. Usa el
/// `ClubBalanceBloc` global (lo da el shell).
class ClubElsaTab extends StatelessWidget {
  const ClubElsaTab({super.key, required this.onSeeChallenges});

  /// «Ver retos» del estado sin puntos: Comunidad · Retos.
  final VoidCallback onSeeChallenges;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocBuilder<ClubBalanceBloc, ClubBalanceState>(
      builder: (context, state) {
        final bloc = context.read<ClubBalanceBloc>();
        final balance = state.balance;
        final Widget body;
        if (balance == null && state.status == ClubStatus.failure) {
          body = ElsaScreenState(
            kind: ElsaScreenStateKind.error,
            title: s.clubElsaErrorTitle,
            message: s.clubElsaErrorMessage,
            actionLabel: s.retry,
            onAction: () => bloc.add(const ClubBalanceStarted(retry: true)),
          );
        } else if (balance == null) {
          body = const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElsaSkeleton(height: 120),
              SizedBox(height: ElsaSpace.space4),
              ElsaSkeleton(height: 120),
              SizedBox(height: ElsaSpace.space4),
              ElsaSkeletonListItem(),
              ElsaSkeletonListItem(),
            ],
          );
        } else if (balance.isEmpty) {
          body = ElsaScreenState(
            kind: ElsaScreenStateKind.empty,
            icon: ElsaIcons.medal,
            title: s.clubElsaEmptyTitle,
            message: s.clubElsaEmptyMessage,
            actionLabel: s.clubElsaSeeChallenges,
            onAction: onSeeChallenges,
          );
        } else {
          body = ClubSummary(state: state, now: bloc.now);
        }
        return ElsaRefresh(
          onRefresh: () async {
            final wait = bloc.stream.firstWhere(
              (x) => x.status != ClubStatus.loading,
            );
            bloc.add(const ClubBalanceStarted());
            await wait;
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: ElsaPageScaffold.contentPadding,
            children: [
              Semantics(
                header: true,
                child: Text(
                  s.clubElsaTitle,
                  style: context.elsaText.titleScreen,
                ),
              ),
              const SizedBox(height: ElsaSpace.space4),
              body,
            ],
          ),
        );
      },
    );
  }
}

/// Resumen del Club con saldo (CLB-011).
class ClubSummary extends StatelessWidget {
  const ClubSummary({super.key, required this.state, required this.now});

  final ClubBalanceState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final nav = Navigator.of(context);
    final balance = state.balance!;
    final progress = state.progress;
    final level = progress.level;
    final expiring = PointsRules.expiring(balance.lots, now);
    final soon = PointsRules.expiringSoon(balance.lots, now);
    final brands = PointsRules.byBrand(balance.lots, now);
    final brandPoints = brands.values.fold(0, (a, b) => a + b);
    final shown = LevelRules.shownBenefits(balance.levelPoints);
    final store = balance.storeEnabled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (soon > 0 && expiring.isNotEmpty) ...[
          ElsaExpiringLotNotice(
            message: s.clubElsaExpiringNotice(
              soon,
              PointsRules.daysLeft(expiring.first, now),
            ),
            actionLabel: store ? s.clubElsaGoToStore : null,
            onAction: store ? () => nav.pushNamed(AppRoutes.store) : null,
          ),
          const SizedBox(height: ElsaSpace.space4),
        ],
        ElsaPointsBalanceCard(
          label: s.clubElsaSpendable,
          points: s.clubElsaNumber(balance.spendable),
          unit: s.clubElsaPointsWord(balance.spendable),
          equivalent: s.clubElsaEquivalent(
            PriceRules.moneyOf(balance.spendable),
          ),
          footer: brandPoints > 0
              ? Text(
                  s.clubElsaBrandSummary(brandPoints),
                  style: t.bodySm.copyWith(color: c.textSecondary),
                )
              : null,
          onTap: () => nav.pushNamed(AppRoutes.clubPoints),
        ),
        if (!store) ...[
          const SizedBox(height: ElsaSpace.space3),
          ElsaNotice(
            message: '${s.clubElsaStoreSoon}. ${s.clubElsaStoreSoonMessage}',
            kind: ElsaNoticeKind.comingSoon,
          ),
        ],
        const SizedBox(height: ElsaSpace.space4),
        ElsaLevelProgress(
          level: s.clubElsaLevel(level.number),
          points: s.clubElsaLevelPoints(balance.levelPoints),
          value: progress.fraction,
          badge: progress.isMax
              ? s.clubElsaMaxBadge
              : state.pro
              ? s.clubElsaProBadge
              : null,
          message: progress.isMax
              ? s.clubElsaMaxLevel
              : s.clubElsaMissingFor(progress.missing, progress.next!.number),
        ),
        const SizedBox(height: ElsaSpace.space6),
        _Benefits(level: level, shown: shown, pro: state.pro),
        const SizedBox(height: ElsaSpace.space6),
        ElsaListGroup(
          rows: [
            ElsaListRow(
              label: s.clubElsaSeeHistory,
              value: '',
              onTap: () => nav.pushNamed(AppRoutes.clubPoints),
            ),
            ElsaListRow(
              label: s.clubElsaRanking,
              value: '',
              onTap: () => nav.pushNamed(AppRoutes.clubRanking),
            ),
            ElsaListRow(
              label: s.clubElsaStore,
              value: '',
              onTap: () => nav.pushNamed(AppRoutes.store),
            ),
            ElsaListRow(
              label: s.clubElsaLevelBenefits,
              value: '',
              onTap: () => nav.pushNamed(AppRoutes.clubBenefits),
            ),
            ElsaListRow(
              label: s.clubElsaMissedPoints,
              value: '',
              onTap: () => nav.pushNamed(AppRoutes.clubMissedPoints),
            ),
            ElsaListRow(
              label: s.clubElsaMyOrders,
              value: '',
              onTap: () => nav.pushNamed(AppRoutes.orders),
            ),
            ElsaListRow(
              label: s.clubElsaInvite,
              value: '',
              onTap: () => nav.pushNamed(AppRoutes.clubReferrals),
            ),
          ],
        ),
      ],
    );
  }
}

class _Benefits extends StatelessWidget {
  const _Benefits({
    required this.level,
    required this.shown,
    required this.pro,
  });

  final ClubLevel level;
  final ClubLevel shown;
  final bool pro;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final upcoming = shown.number != level.number;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            upcoming
                ? s.clubElsaBenefitsOfLevel(shown.number)
                : s.clubElsaBenefitsOfYourLevel,
            style: t.titleSection,
          ),
        ),
        if (upcoming) ...[
          const SizedBox(height: ElsaSpace.space1),
          Text(
            s.clubElsaReachLevel(shown.number),
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
        ],
        const SizedBox(height: ElsaSpace.space2),
        if (shown.benefits.isEmpty)
          Text(
            s.clubElsaNoBenefits,
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
        for (final b in shown.benefits)
          ElsaBenefitRow(
            icon: benefitIcon(b.kind),
            title: s.benefit(b),
            locked: upcoming || !pro,
            status: !pro ? s.clubElsaOnlyPro : null,
            statusKind: ElsaStatus.info,
          ),
        if (!pro) ...[
          const SizedBox(height: ElsaSpace.space2),
          ElsaNotice(message: s.clubElsaFreemiumCap, kind: ElsaNoticeKind.info),
          const SizedBox(height: ElsaSpace.space3),
          ElsaButton(
            label: s.clubElsaKnowPro,
            variant: ElsaButtonVariant.outlineBrand,
            expand: true,
            onPressed: () => requestPro(context, ProFeature.clubBenefits),
          ),
        ],
      ],
    );
  }
}
