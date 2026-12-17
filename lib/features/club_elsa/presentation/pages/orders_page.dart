import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/club_status.dart';
import '../bloc/orders/orders_bloc.dart';
import '../widgets/club_elsa_texts.dart';

/// Mis pedidos (CLB-017).
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    return BlocProvider(
      create: (_) => sl<OrdersBloc>()..add(const OrdersStarted()),
      child: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) => ElsaPageScaffold(
          title: s.ordersTitle,
          onToggleTheme: onToggleTheme,
          body: switch (state.status) {
            ClubStatus.initial || ClubStatus.loading => const Column(
              children: [ElsaSkeletonListItem(), ElsaSkeletonListItem()],
            ),
            ClubStatus.failure => ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: s.clubElsaErrorTitle,
              message: s.clubFailure(state.failure),
              actionLabel: s.retry,
              onAction: () =>
                  context.read<OrdersBloc>().add(const OrdersStarted()),
            ),
            ClubStatus.ready when state.orders.isEmpty => ElsaScreenState(
              kind: ElsaScreenStateKind.empty,
              icon: ElsaIcons.package,
              title: s.ordersEmptyTitle,
              message: s.ordersEmptyMessage,
            ),
            ClubStatus.ready => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final o in state.orders) ...[
                  ElsaCard(
                    semanticLabel:
                        '${s.orderNumber(o.number)}, ${s.orderStatus(o.status)}',
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.order,
                      arguments: OrderArgs(o.id, order: o),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.orderNumber(o.number), style: t.titleMd),
                              Text(o.title, style: t.bodySm),
                              Text(
                                s.orderSummary(o.createdAt, o.money),
                                style: t.caption.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: ElsaSpace.space2),
                        ElsaBadge(
                          label: s.orderStatus(o.status),
                          status: orderStatusKind(o.status),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: ElsaSpace.space2),
                ],
              ],
            ),
          },
        ),
      ),
    );
  }
}
