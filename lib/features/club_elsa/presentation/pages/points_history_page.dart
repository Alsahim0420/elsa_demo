import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club_elsa.dart';
import '../../domain/entities/club_elsa_failure.dart';
import '../../domain/services/club_elsa_rules.dart';
import '../../domain/usecases/club_elsa_usecases.dart';
import '../bloc/club_status.dart';
import '../bloc/points_history/points_history_bloc.dart';
import '../widgets/club_elsa_texts.dart';

enum _Tab { history, expiring }

/// Historial de puntos y lotes por vencer (CLB-012).
class PointsHistoryPage extends StatefulWidget {
  const PointsHistoryPage({
    super.key,
    this.args = const ClubPointsArgs(),
    this.onToggleTheme,
  });

  final ClubPointsArgs args;
  final VoidCallback? onToggleTheme;

  @override
  State<PointsHistoryPage> createState() => _PointsHistoryPageState();
}

class _PointsHistoryPageState extends State<PointsHistoryPage> {
  late _Tab _tab = widget.args.expiring ? _Tab.expiring : _Tab.history;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocProvider(
      create: (_) => sl<PointsHistoryBloc>()..add(const PointsHistoryStarted()),
      child: BlocBuilder<PointsHistoryBloc, PointsHistoryState>(
        builder: (context, state) => ElsaPageScaffold(
          title: s.clubElsaHistoryTitle,
          onToggleTheme: widget.onToggleTheme,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElsaSegmented<_Tab>(
                options: {
                  _Tab.history: s.clubElsaTabHistory,
                  _Tab.expiring: s.clubElsaTabExpiring,
                },
                selected: _tab,
                semanticLabel: s.clubElsaHistoryTitle,
                onChanged: (x) => setState(() => _tab = x),
              ),
              const SizedBox(height: ElsaSpace.space4),
              switch (_tab) {
                _Tab.history => _History(state: state),
                _Tab.expiring => _Expiring(state: state),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.state});

  final PointsHistoryState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<PointsHistoryBloc>();
    final Widget list;
    if (state.status == ClubStatus.loading ||
        state.status == ClubStatus.initial) {
      list = const Column(
        children: [
          ElsaSkeletonListItem(),
          ElsaSkeletonListItem(),
          ElsaSkeletonListItem(),
        ],
      );
    } else if (state.status == ClubStatus.failure) {
      final offline = state.failure == ClubElsaFailureType.offline;
      list = ElsaScreenState(
        kind: offline ? ElsaScreenStateKind.offline : ElsaScreenStateKind.error,
        title: offline ? s.clubElsaOfflineTitle : s.clubElsaErrorTitle,
        message: offline ? s.clubElsaOfflineMessage : s.clubElsaLoadFailed,
        actionLabel: s.retry,
        onAction: () => bloc.add(const PointsHistoryStarted()),
      );
    } else if (state.items.isEmpty) {
      list = ElsaScreenState(
        kind: ElsaScreenStateKind.empty,
        title: s.clubElsaNoMovementsTitle,
        message: s.clubElsaNoMovementsMessage,
      );
    } else {
      list = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final m in state.items)
            ElsaPointsMovementRow(
              title: m.title,
              detail: s.clubElsaMovementDetail(m.at, s.movementKind(m.kind)),
              points: s.clubElsaSigned(m.points),
              positive: m.points > 0,
            ),
          if (state.loadingMore)
            const ElsaListFooter.loading()
          else if (state.hasMore)
            Padding(
              padding: const EdgeInsets.only(top: ElsaSpace.space2),
              child: ElsaButton(
                label: state.moreFailed
                    ? s.clubElsaLoadMoreFailed
                    : s.clubElsaLoadMore,
                variant: ElsaButtonVariant.outlineNeutral,
                expand: true,
                onPressed: () => bloc.add(const PointsHistoryMoreRequested()),
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaChipTabs<MovementFilter>(
          options: {
            for (final f in MovementFilter.values) f: s.movementFilter(f),
          },
          selected: state.filter,
          semanticLabel: s.clubElsaTabHistory,
          onChanged: (f) => bloc.add(PointsHistoryFilterChanged(f)),
        ),
        const SizedBox(height: ElsaSpace.space2),
        list,
        if (state.balance != null) ...[
          const SizedBox(height: ElsaSpace.space4),
          Text(
            s.clubElsaSpendableFooter(state.balance!.spendable),
            style: t.bodySmMedium.copyWith(color: c.textSecondary),
          ),
        ],
      ],
    );
  }
}

class _Expiring extends StatelessWidget {
  const _Expiring({required this.state});

  final PointsHistoryState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final now = sl<ClubClock>()();
    final balance = state.balance;
    if (balance == null) {
      return const Column(
        children: [ElsaSkeletonListItem(), ElsaSkeletonListItem()],
      );
    }
    final lots = PointsRules.expiring(balance.lots, now);
    final brands = PointsRules.brandBalances(balance.lots, now);
    final soon = PointsRules.expiringSoon(balance.lots, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (soon > 0 && lots.isNotEmpty) ...[
          ElsaExpiringLotNotice(
            message: s.clubElsaExpiringNotice(
              soon,
              PointsRules.daysLeft(lots.first, now),
            ),
            actionLabel: balance.storeEnabled ? s.clubElsaGoToStore : null,
            onAction: balance.storeEnabled
                ? () => Navigator.of(context).pushNamed(AppRoutes.store)
                : null,
          ),
          const SizedBox(height: ElsaSpace.space3),
        ],
        if (lots.isEmpty)
          ElsaScreenState(
            kind: ElsaScreenStateKind.empty,
            icon: ElsaIcons.hourglass,
            title: s.clubElsaNoLotsTitle,
            message: s.clubElsaNoLotsMessage,
          )
        else ...[
          Text(
            s.clubElsaFefo,
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space2),
          for (final l in lots)
            ElsaPointsMovementRow(
              title: s.clubElsaPoints(l.points),
              detail:
                  '${s.clubElsaDaysLeft(PointsRules.daysLeft(l, now))} · '
                  '${s.clubElsaExpiresOn(l.expiresAt)}',
              points: '',
              positive: PointsRules.daysLeft(l, now) > PointsRules.warnDays,
              icon: ElsaIcons.hourglass,
            ),
        ],
        if (brands.isNotEmpty) ...[
          const SizedBox(height: ElsaSpace.space4),
          ElsaListGroup(
            rows: [
              ElsaListRow(
                label: s.clubElsaBrandBalances,
                value: s.clubElsaPoints(brands.fold(0, (a, b) => a + b.points)),
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.clubBrands),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Saldos por marca (CLB-012): solo se gastan en productos de esa marca.
class BrandBalancesPage extends StatelessWidget {
  const BrandBalancesPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final now = sl<ClubClock>()();
    return BlocProvider(
      create: (_) => sl<PointsHistoryBloc>()..add(const PointsHistoryStarted()),
      child: BlocBuilder<PointsHistoryBloc, PointsHistoryState>(
        builder: (context, state) {
          final balance = state.balance;
          final brands = balance == null
              ? const <BrandBalance>[]
              : PointsRules.brandBalances(balance.lots, now);
          return ElsaPageScaffold(
            title: s.clubElsaBrandBalances,
            onToggleTheme: onToggleTheme,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.clubElsaBrandNote,
                  style: t.bodySm.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: ElsaSpace.space3),
                if (balance == null && state.status == ClubStatus.failure)
                  ElsaScreenState(
                    kind: ElsaScreenStateKind.error,
                    title: s.clubElsaErrorTitle,
                    message: s.clubElsaLoadFailed,
                    actionLabel: s.retry,
                    onAction: () => context.read<PointsHistoryBloc>().add(
                      const PointsHistoryStarted(),
                    ),
                  )
                else if (balance == null)
                  const ElsaSkeletonListItem()
                else if (brands.isEmpty)
                  ElsaScreenState(
                    kind: ElsaScreenStateKind.empty,
                    title: s.clubElsaNoBrandsTitle,
                    message: s.clubElsaNoBrandsMessage,
                  )
                else
                  for (final b in brands)
                    ElsaBrandBalanceRow(
                      brand: b.brand.name,
                      points: s.clubElsaPoints(b.points),
                      detail: [
                        if (b.source.isNotEmpty) b.source,
                        s.clubElsaExpiresOn(b.expiresAt),
                      ].join(' · '),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
