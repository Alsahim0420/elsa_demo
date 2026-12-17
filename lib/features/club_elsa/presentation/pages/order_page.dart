import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club_store.dart';
import '../../domain/services/club_elsa_rules.dart';
import '../../domain/usecases/club_elsa_usecases.dart';
import '../bloc/club_status.dart';
import '../bloc/order/order_bloc.dart';
import '../widgets/club_elsa_texts.dart';

/// Detalle del pedido (CLB-017): estado, productos, pago y envío. Pagar lo
/// que quedó por pagar, cancelar (confirmación) y pedir devolución.
class OrderPage extends StatelessWidget {
  const OrderPage({super.key, required this.args, this.onToggleTheme});

  final OrderArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocProvider(
      create: (_) =>
          sl<OrderBloc>()..add(OrderStarted(args.id, order: args.order)),
      child: BlocConsumer<OrderBloc, OrderState>(
        listenWhen: (a, b) => a.doneId != b.doneId || a.noticeId != b.noticeId,
        listener: (context, state) {
          if (state.busy != null) return;
          final o = state.order;
          final String message;
          var status = ElsaStatus.success;
          if (state.notice != null && state.done == null) {
            message = s.clubFailure(state.notice);
            status = ElsaStatus.danger;
          } else {
            switch (state.done) {
              case OrderAction.cancel:
                message = s.orderCancelledDone;
              case OrderAction.pay when o?.status == OrderStatus.paid:
                message = s.orderPaidDone;
              case OrderAction.pay
                  when o?.status == OrderStatus.paymentRejected:
                message = s.cartRejected;
                status = ElsaStatus.danger;
              case OrderAction.pay:
                return;
              case OrderAction.requestReturn:
                message = s.orderReturnSent;
              case null:
                message = s.clubFailure(state.notice);
                status = ElsaStatus.danger;
            }
          }
          showElsaToast(context, message: message, status: status);
        },
        builder: (context, state) => ElsaPageScaffold(
          title: s.orderTitle,
          onToggleTheme: onToggleTheme,
          body: switch (state.status) {
            ClubStatus.initial || ClubStatus.loading => const Column(
              children: [ElsaSkeleton(height: 120), ElsaSkeletonListItem()],
            ),
            ClubStatus.failure => ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: s.clubElsaErrorTitle,
              message: s.clubFailure(state.failure),
              actionLabel: s.retry,
              onAction: () =>
                  context.read<OrderBloc>().add(OrderStarted(args.id)),
            ),
            ClubStatus.ready => _Order(state: state),
          },
        ),
      ),
    );
  }
}

class _Order extends StatelessWidget {
  const _Order({required this.state});

  final OrderState state;

  Future<void> _cancel(BuildContext context, Order o) async {
    final s = context.strings;
    final bloc = context.read<OrderBloc>();
    final yes = await showElsaDialog<bool>(
      context: context,
      builder: (dialog) => ElsaDialog(
        title: s.orderCancelTitle,
        message: s.orderCancelMessage(o.pointsUsed),
        primaryLabel: s.orderCancelYes,
        onPrimary: () => Navigator.of(dialog).pop(true),
        secondaryLabel: s.orderKeep,
        onSecondary: () => Navigator.of(dialog).pop(false),
      ),
    );
    if (yes ?? false) bloc.add(const OrderCancelRequested());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final o = state.order!;
    final now = sl<ClubClock>()();
    final bloc = context.read<OrderBloc>();
    final deadline = OrderRules.returnDeadline(o);
    final canReturn = OrderRules.canRequestReturn(o, now);
    final canPay = OrderRules.canPay(o, now);
    final canCancel = OrderRules.canCancel(o);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.orderNumber(o.number), style: t.titleSection),
        Text(
          s.mediumDate(o.createdAt),
          style: t.bodySm.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: ElsaSpace.space3),
        ElsaOrderStatus(
          label: s.orderStatus(o.status),
          status: orderStatusKind(o.status),
          steps: o.paidAt == null
              ? const []
              : [
                  ElsaOrderStep(
                    title: s.orderStepPaid,
                    date: s.mediumDate(o.paidAt!),
                    done: true,
                  ),
                  ElsaOrderStep(
                    title: s.orderStepShipped,
                    date: o.shippedAt == null
                        ? null
                        : s.mediumDate(o.shippedAt!),
                    done: o.shippedAt != null,
                  ),
                  ElsaOrderStep(
                    title: s.orderStepDelivered,
                    date: o.deliveredAt != null
                        ? s.mediumDate(o.deliveredAt!)
                        : null,
                    done: o.deliveredAt != null,
                  ),
                ],
        ),
        const SizedBox(height: ElsaSpace.space4),
        Text(s.orderProducts, style: t.titleMd),
        const SizedBox(height: ElsaSpace.space2),
        for (final l in o.lines)
          Padding(
            padding: const EdgeInsets.only(bottom: ElsaSpace.space2),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    [l.name, if (l.size != null) l.size!].join(' · '),
                    style: t.bodySm,
                  ),
                ),
                Text(s.eventMoney(l.price), style: t.bodySmMedium),
              ],
            ),
          ),
        const SizedBox(height: ElsaSpace.space2),
        ElsaCartSummary(
          lines: [
            ElsaSummaryLine(s.cartSubtotal, s.eventMoney(o.subtotal)),
            if (o.pointsUsed > 0)
              ElsaSummaryLine(
                '${s.cartPointsUsed} (${s.clubElsaNumber(o.pointsUsed)})',
                '- ${s.eventMoney(PriceRules.moneyOf(o.pointsUsed))}',
                highlight: true,
              ),
          ],
          totalLabel: s.cartTotal,
          total: s.eventMoney(o.money),
        ),
        if (o.tracking != null) ...[
          const SizedBox(height: ElsaSpace.space4),
          Text(s.orderShipping, style: t.titleMd),
          const SizedBox(height: ElsaSpace.space1),
          Text(s.orderTracking(o.carrier ?? '', o.tracking!), style: t.bodySm),
          if (o.estimatedAt != null && o.deliveredAt == null)
            Text(
              s.orderEstimated(o.estimatedAt!),
              style: t.bodySm.copyWith(color: c.textSecondary),
            ),
        ],
        if (o.returnReason != null) ...[
          const SizedBox(height: ElsaSpace.space3),
          ElsaNotice(
            message: s.returnReason(o.returnReason!),
            kind: ElsaNoticeKind.info,
          ),
        ],
        if (canPay) ...[
          const SizedBox(height: ElsaSpace.space3),
          if (o.pointsUsed > 0)
            Text(
              s.cartReservedNote,
              style: t.bodySm.copyWith(color: c.textSecondary),
            ),
          const SizedBox(height: ElsaSpace.space3),
          ElsaButton(
            label: s.cartPayOnWeb,
            expand: true,
            loading: state.busy == OrderAction.pay,
            onPressed: state.busy != null
                ? null
                : () => bloc.add(const OrderPayRequested()),
          ),
        ],
        if (canReturn) ...[
          const SizedBox(height: ElsaSpace.space4),
          if (deadline != null)
            Text(
              s.orderReturnUntil(deadline),
              style: t.bodySm.copyWith(color: c.textSecondary),
            ),
          const SizedBox(height: ElsaSpace.space2),
          ElsaButton(
            label: s.orderRequestReturn,
            variant: ElsaButtonVariant.outlineNeutral,
            expand: true,
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.orderReturn,
              arguments: OrderArgs(o.id, order: o),
            ),
          ),
        ],
        if (canCancel) ...[
          const SizedBox(height: ElsaSpace.space2),
          ElsaButton(
            label: s.orderCancel,
            variant: ElsaButtonVariant.text,
            expand: true,
            loading: state.busy == OrderAction.cancel,
            onPressed: state.busy != null ? null : () => _cancel(context, o),
          ),
        ],
      ],
    );
  }
}

/// Pedir devolución (CLB-017): motivo, detalle y confirmación que explica
/// qué pasa con los puntos.
class OrderReturnPage extends StatelessWidget {
  const OrderReturnPage({super.key, required this.args});

  final OrderArgs args;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocProvider(
      create: (_) =>
          sl<OrderBloc>()..add(OrderStarted(args.id, order: args.order)),
      child: BlocConsumer<OrderBloc, OrderState>(
        listenWhen: (a, b) => a.doneId != b.doneId || a.noticeId != b.noticeId,
        listener: (context, state) {
          if (state.done == OrderAction.requestReturn) {
            showElsaToast(context, message: s.orderReturnSent);
            Navigator.of(context).pop();
          } else if (state.notice != null) {
            showElsaToast(
              context,
              message: s.clubFailure(state.notice),
              status: ElsaStatus.danger,
            );
          }
        },
        builder: (context, state) => ElsaPageScaffold(
          title: s.orderRequestReturn,
          body: state.order == null
              ? const ElsaSkeletonListItem()
              : _ReturnForm(state: state),
        ),
      ),
    );
  }
}

class _ReturnForm extends StatelessWidget {
  const _ReturnForm({required this.state});

  final OrderState state;

  Future<void> _send(BuildContext context) async {
    final s = context.strings;
    final bloc = context.read<OrderBloc>();
    if (state.reason == null) {
      bloc.add(const OrderReturnSubmitted());
      return;
    }
    final yes = await showElsaDialog<bool>(
      context: context,
      builder: (dialog) => ElsaDialog(
        title: s.returnConfirmTitle,
        message: s.returnConfirmMessage(state.order!.pointsUsed),
        primaryLabel: s.returnConfirmYes,
        onPrimary: () => Navigator.of(dialog).pop(true),
        secondaryLabel: s.cancel,
        onSecondary: () => Navigator.of(dialog).pop(false),
      ),
    );
    if (yes ?? false) bloc.add(const OrderReturnSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<OrderBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(state.order!.title, style: t.titleMd),
        const SizedBox(height: ElsaSpace.space2),
        Text(s.returnIntro, style: t.bodySm),
        const SizedBox(height: ElsaSpace.space3),
        for (final r in ReturnReason.values) ...[
          ElsaSelectableCard(
            title: s.returnReason(r),
            selected: state.reason == r,
            onTap: () => bloc.add(OrderReturnReasonChanged(r)),
          ),
          const SizedBox(height: ElsaSpace.space2),
        ],
        if (state.reasonError != null)
          Text(
            s.fieldError(state.reasonError)!,
            style: t.caption.copyWith(color: c.statusDangerFg),
          ),
        const SizedBox(height: ElsaSpace.space2),
        ElsaTextField(
          label: s.returnDetail,
          placeholder: s.returnDetailPlaceholder,
          errorText: s.fieldError(state.detailError),
          onChanged: (v) => bloc.add(OrderReturnDetailChanged(v)),
        ),
        const SizedBox(height: ElsaSpace.space4),
        ElsaButton(
          label: s.returnSend,
          expand: true,
          loading: state.busy == OrderAction.requestReturn,
          onPressed: state.busy != null ? null : () => _send(context),
        ),
      ],
    );
  }
}
