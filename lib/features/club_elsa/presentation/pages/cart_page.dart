import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club_store.dart';
import '../../domain/services/club_elsa_rules.dart';
import '../bloc/cart/cart_bloc.dart';
import '../bloc/club_balance/club_balance_bloc.dart';
import '../bloc/club_status.dart';
import '../widgets/club_elsa_texts.dart';

/// Carrito (CLB-016): «Usar mis puntos» (previsualización), resumen y
/// pagar. Tras pagar muestra el pedido confirmado o el pago pendiente con
/// los puntos reservados.
class CartPage extends StatelessWidget {
  const CartPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocProvider(
      create: (_) => sl<CartBloc>()..add(const CartStarted()),
      child: BlocConsumer<CartBloc, CartState>(
        listenWhen: (a, b) =>
            a.noticeId != b.noticeId || a.orderId != b.orderId,
        listener: (context, state) {
          final order = state.order;
          if (state.paying) return;
          if (order != null && order.status == OrderStatus.paymentRejected) {
            showElsaToast(
              context,
              message: s.cartRejected,
              status: ElsaStatus.danger,
            );
          } else if (state.notice != null &&
              order?.status != OrderStatus.paid) {
            showElsaToast(
              context,
              message: s.clubFailure(state.notice),
              status: ElsaStatus.danger,
            );
          }
        },
        builder: (context, state) {
          final order = state.order;
          final done =
              order != null &&
              (order.status == OrderStatus.paid ||
                  order.status == OrderStatus.awaitingPayment ||
                  order.status == OrderStatus.paymentPending);
          return ElsaPageScaffold(
            title: s.cartTitle,
            onToggleTheme: onToggleTheme,
            body: done
                ? _Result(order: order)
                : switch (state.status) {
                    ClubStatus.initial || ClubStatus.loading => const Column(
                      children: [
                        ElsaSkeletonListItem(),
                        ElsaSkeletonListItem(),
                      ],
                    ),
                    ClubStatus.failure => ElsaScreenState(
                      kind: ElsaScreenStateKind.error,
                      title: s.clubElsaErrorTitle,
                      message: s.clubFailure(state.failure),
                      actionLabel: s.retry,
                      onAction: () =>
                          context.read<CartBloc>().add(const CartStarted()),
                    ),
                    ClubStatus.ready when state.cart.isEmpty => ElsaScreenState(
                      kind: ElsaScreenStateKind.empty,
                      icon: ElsaIcons.shoppingCart,
                      title: s.cartEmptyTitle,
                      message: s.cartEmptyMessage,
                      actionLabel: s.clubElsaGoToStore,
                      onAction: () => Navigator.of(context).pop(),
                    ),
                    ClubStatus.ready => _Cart(state: state),
                  },
          );
        },
      ),
    );
  }
}

class _Cart extends StatelessWidget {
  const _Cart({required this.state});

  final CartState state;

  Future<void> _clear(BuildContext context) async {
    final s = context.strings;
    final bloc = context.read<CartBloc>();
    final yes = await showElsaDialog<bool>(
      context: context,
      builder: (dialog) => ElsaDialog(
        title: s.cartClearTitle,
        message: s.cartClearMessage,
        primaryLabel: s.cartClearYes,
        onPrimary: () => Navigator.of(dialog).pop(true),
        secondaryLabel: s.cancel,
        onSecondary: () => Navigator.of(dialog).pop(false),
      ),
    );
    if (yes ?? false) bloc.add(const CartCleared());
  }

  /// Confirma qué pasa con los puntos antes de abrir la pasarela.
  Future<void> _pay(BuildContext context, PointsQuote q) async {
    final s = context.strings;
    final bloc = context.read<CartBloc>();
    final yes = await showElsaSheet<bool>(
      context: context,
      builder: (sheet) => ElsaSheet(
        title: s.cartConfirmTitle,
        message: q.money == 0
            ? s.cartConfirmPointsOnly(q.totalPoints)
            : s.cartConfirmMessage(q.totalPoints, q.money),
        children: [
          ElsaButton(
            label: s.cartConfirmYes,
            expand: true,
            onPressed: () => Navigator.of(sheet).pop(true),
          ),
          const SizedBox(height: ElsaSpace.space2),
          ElsaButton(
            label: s.cancel,
            variant: ElsaButtonVariant.text,
            expand: true,
            onPressed: () => Navigator.of(sheet).pop(false),
          ),
        ],
      ),
    );
    if (yes ?? false) bloc.add(const CartPayRequested());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<CartBloc>();
    final club = sl<ClubBalanceBloc>().state;
    final q = state.quote;
    final blocked = s.redeemBlock(q?.blocked);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final l in state.cart.lines)
          Padding(
            padding: const EdgeInsets.only(bottom: ElsaSpace.space2),
            child: ElsaCard(
              child: Row(
                children: [
                  Icon(
                    productIcon(l.product.category),
                    size: ElsaSize.iconLg,
                    color: c.textSecondary,
                  ),
                  const SizedBox(width: ElsaSpace.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.product.name, style: t.bodySmSemibold),
                        Text(
                          s.cartLineDetail(l.size, l.quantity),
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                        Text(
                          s.eventMoney(
                            PriceRules.unitPrice(
                                  l.product,
                                  pro: club.pro,
                                  level: club.level,
                                ) *
                                l.quantity,
                          ),
                          style: t.bodySm,
                        ),
                      ],
                    ),
                  ),
                  ElsaIconButton(
                    icon: ElsaIcons.x,
                    size: ElsaSize.iconSm,
                    semanticLabel: '${s.cartRemove} ${l.product.name}',
                    onPressed: state.paying
                        ? null
                        : () => bloc.add(CartLineRemoved(l.id)),
                  ),
                ],
              ),
            ),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: ElsaButton(
            label: s.cartClear,
            variant: ElsaButtonVariant.text,
            onPressed: state.paying ? null : () => _clear(context),
          ),
        ),
        const SizedBox(height: ElsaSpace.space2),
        ElsaCard(
          child: Row(
            children: [
              Icon(ElsaIcons.coins, size: ElsaSize.iconMd, color: c.textBrand),
              const SizedBox(width: ElsaSpace.space2),
              Expanded(child: Text(s.cartUsePoints, style: t.bodySmMedium)),
              ElsaToggle(
                value: state.usePoints && q?.blocked == null,
                semanticLabel: s.cartUsePoints,
                onChanged: q?.blocked != null || state.paying
                    ? null
                    : (v) => bloc.add(CartUsePointsToggled(v)),
              ),
            ],
          ),
        ),
        if (blocked != null) ...[
          const SizedBox(height: ElsaSpace.space2),
          ElsaNotice(message: blocked, kind: ElsaNoticeKind.warning),
        ],
        const SizedBox(height: ElsaSpace.space3),
        if (q != null)
          ElsaCartSummary(
            lines: [
              ElsaSummaryLine(s.cartSubtotal, s.eventMoney(q.subtotal)),
              if (q.pointsUsed > 0)
                ElsaSummaryLine(
                  '${s.cartPointsUsed} (${s.clubElsaNumber(q.pointsUsed)})',
                  '- ${s.eventMoney(PriceRules.moneyOf(q.pointsUsed))}',
                  highlight: true,
                ),
              if (q.brandPointsUsed > 0)
                ElsaSummaryLine(
                  '${s.cartBrandPointsUsed} '
                      '(${s.clubElsaNumber(q.brandPointsUsed)})',
                  '- ${s.eventMoney(PriceRules.moneyOf(q.brandPointsUsed))}',
                  highlight: true,
                ),
            ],
            totalLabel: s.cartTotal,
            total: s.eventMoney(q.money),
            note: q.blocked == null ? s.cartCap(q.pointsCap) : null,
          ),
        const SizedBox(height: ElsaSpace.space4),
        ElsaButton(
          label: q == null || q.money > 0
              ? s.cartPay(q?.money ?? 0)
              : s.cartRedeem,
          expand: true,
          loading: state.paying,
          onPressed: q == null || state.paying ? null : () => _pay(context, q),
        ),
      ],
    );
  }
}

/// Pedido confirmado o pago pendiente (CLB-016 · Pago pendiente).
class _Result extends StatelessWidget {
  const _Result({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final nav = Navigator.of(context);
    void openOrder() => nav.pushReplacementNamed(
      AppRoutes.order,
      arguments: OrderArgs(order.id, order: order),
    );
    if (order.status == OrderStatus.paid) {
      return ElsaScreenState(
        kind: ElsaScreenStateKind.success,
        title: s.cartPaidTitle,
        message: s.cartPaidMessage(order.number),
        actionLabel: s.cartSeeOrder,
        onAction: openOrder,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaOrderStatus(label: s.cartPendingTitle, status: ElsaStatus.warning),
        const SizedBox(height: ElsaSpace.space3),
        Text(s.orderNumber(order.number), style: t.titleSection),
        const SizedBox(height: ElsaSpace.space3),
        ElsaCartSummary(
          lines: [
            ElsaSummaryLine(s.cartSubtotal, s.eventMoney(order.subtotal)),
            if (order.pointsUsed > 0)
              ElsaSummaryLine(
                s.cartReserved(order.pointsUsed),
                '- ${s.eventMoney(PriceRules.moneyOf(order.pointsUsed))}',
                highlight: true,
              ),
          ],
          totalLabel: s.cartTotal,
          total: s.eventMoney(order.money),
        ),
        const SizedBox(height: ElsaSpace.space3),
        Text(
          s.cartReservedNote,
          style: t.bodySm.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: ElsaSpace.space4),
        ElsaButton(label: s.cartPayOnWeb, expand: true, onPressed: openOrder),
      ],
    );
  }
}
