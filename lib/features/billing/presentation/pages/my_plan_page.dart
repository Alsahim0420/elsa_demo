import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/billing_failure.dart';
import '../../domain/entities/payment.dart';
import '../../domain/entities/pro_plan.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/services/subscription_rules.dart';
import '../bloc/my_plan/my_plan_bloc.dart';
import '../widgets/billing_texts.dart';

/// Mi plan (PAG-013): el plan, el próximo cobro y el medio; cambiar de
/// plan (PAG-014) y cancelar la renovación (PAG-015). «Canjear un código»
/// y «Restaurar suscripción» al final (propuesto).
class MyPlanPage extends StatelessWidget {
  const MyPlanPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<MyPlanBloc>()..add(const MyPlanStarted()),
    child: _MyPlanView(onToggleTheme: onToggleTheme),
  );
}

class _MyPlanView extends StatelessWidget {
  const _MyPlanView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocConsumer<MyPlanBloc, MyPlanState>(
      listenWhen: (a, b) => a.doneId != b.doneId,
      listener: (context, state) {
        final (message, status) = switch (state.done) {
          MyPlanDone.cancelled => (s.myPlanCancelled, ElsaStatus.success),
          MyPlanDone.planChanged => (s.myPlanChanged, ElsaStatus.success),
          MyPlanDone.failed => (s.proSaveFailed, ElsaStatus.danger),
          MyPlanDone.none => (null, ElsaStatus.info),
        };
        if (message != null) {
          showElsaToast(context, message: message, status: status);
        }
      },
      builder: (context, state) => ElsaPageScaffold(
        title: s.myPlanTitle,
        onToggleTheme: onToggleTheme,
        body: switch (state.status) {
          MyPlanStatus.loading => const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElsaSkeleton(height: 72),
              SizedBox(height: ElsaSpace.space4),
              ElsaSkeletonListItem(),
              ElsaSkeletonListItem(),
            ],
          ),
          MyPlanStatus.failure => ElsaScreenState(
            kind: ElsaScreenStateKind.error,
            title: s.myPlanError,
            message: s.proSaveFailed,
            actionLabel: s.retry,
            onAction: () =>
                context.read<MyPlanBloc>().add(const MyPlanStarted()),
          ),
          MyPlanStatus.ready => _Content(state: state),
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});

  final MyPlanState state;

  Future<void> _cancel(BuildContext context, DateTime until) async {
    final s = context.strings;
    final bloc = context.read<MyPlanBloc>();
    final yes = await showElsaDialog<bool>(
      context: context,
      builder: (dialog) => ElsaDialog(
        title: s.myPlanCancelTitle,
        message: s.myPlanCancelMessage(until),
        primaryLabel: s.myPlanKeepPro,
        onPrimary: () => Navigator.of(dialog).pop(false),
        secondaryLabel: s.myPlanYesCancel,
        onSecondary: () => Navigator.of(dialog).pop(true),
      ),
    );
    if (yes ?? false) bloc.add(const MyPlanCancelConfirmed());
  }

  Future<void> _changePlan(BuildContext context) async {
    final bloc = context.read<MyPlanBloc>();
    bloc.add(MyPlanChangePlanSelected(state.nextPlan?.id ?? ''));
    await showElsaModal<void>(
      context: context,
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const _ChangePlanSheet()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final nav = Navigator.of(context);
    final sub = state.subscription!;
    final end = sub.endsAt;
    final plan = sub.plan;
    final planName = s.myPlanName(
      plan == null ? null : s.planLower(plan.period),
    );
    void buy() => nav.pushNamed(AppRoutes.checkout);
    void updateMethod() => nav.pushNamed(
      AppRoutes.checkout,
      arguments: const CheckoutArgs(mode: CheckoutMode.updateMethod),
    );

    Widget header(String name, {String? body, bool pro = true}) => ElsaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.myPlanYourPlan.toUpperCase(),
            style: t.labelCaps.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space1),
          Row(
            children: [
              Expanded(child: Text(name, style: t.titleSection)),
              if (pro)
                ElsaBadge(label: s.proChipPro, status: ElsaStatus.success),
            ],
          ),
          if (body != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            Text(body, style: t.bodySm.copyWith(color: c.textSecondary)),
          ],
        ],
      ),
    );

    ElsaListGroup rows({bool renew = true}) => ElsaListGroup(
      rows: [
        if (sub.nextChargeAt != null && sub.nextChargePrice != null)
          ElsaListRow(
            label: s.myPlanNextCharge,
            value: '${s.longDate(sub.nextChargeAt!)} · ${sub.nextChargePrice!}',
            maxLines: 2,
          ),
        if (sub.method != null)
          ElsaListRow(label: s.myPlanMethod, value: sub.method!.label),
        if (renew)
          ElsaListRow(
            label: s.myPlanAutoRenew,
            value: sub.renews ? s.myPlanActive : s.myPlanInactive,
          ),
      ],
    );

    final children = <Widget>[];
    void gap([double h = ElsaSpace.space4]) =>
        children.add(SizedBox(height: h));
    void notice(String m, [ElsaNoticeKind k = ElsaNoticeKind.info]) {
      children.add(ElsaNotice(message: m, kind: k));
      gap();
    }

    if (sub.scheduledPlan != null && end != null) {
      notice(s.myPlanScheduled(s.planLower(sub.scheduledPlan!.period), end));
    }

    switch (state.view) {
      case MyPlanView.freemium:
        children.add(
          header(s.tierFreemium, body: s.myPlanFreemiumBody, pro: false),
        );
        if (sub.pendingPlan != null) {
          gap();
          children.add(
            ElsaNotice(
              message: s.proPendingPaymentNotice,
              kind: ElsaNoticeKind.info,
            ),
          );
        }
        gap();
        children.add(
          ElsaButton(
            label: s.wantPro,
            expand: true,
            onPressed: sub.pendingPlan == null ? buy : null,
          ),
        );
      case MyPlanView.trial:
        final trial14 = sub.trialDaysTotal >= 14 && sub.extension == null;
        if (trial14 && end != null) {
          children.add(header(s.myPlanTrialName));
          gap();
          children.add(
            ElsaListGroup(
              rows: [
                ElsaListRow(label: s.myPlanEndsLabel, value: s.shortDate(end)),
                ElsaListRow(
                  label: s.myPlanMethod,
                  value: s.myPlanTrialNoMethod,
                ),
              ],
            ),
          );
          gap();
          children.add(
            Text(
              s.myPlanTrial14Note(end),
              style: t.bodySm.copyWith(color: c.textSecondary),
            ),
          );
        } else {
          children.add(
            header(
              s.myPlanTrialName,
              body: end == null
                  ? null
                  : '${s.myPlanTrialLeft(state.daysLeft)} · '
                        '${s.myPlanTrialEnds(end)}',
            ),
          );
        }
        gap();
        children.add(
          ElsaButton(label: s.wantPro, expand: true, onPressed: buy),
        );
      case MyPlanView.trialWithPlan:
        if (end != null) {
          notice(s.myPlanTrialExtended(end), ElsaNoticeKind.success);
        }
        children.add(header(planName));
        gap();
        children.add(rows());
        gap();
        children.add(_methodLink(context, updateMethod));
      case MyPlanView.renewing:
      case MyPlanView.ending:
      case MyPlanView.grace:
        if (state.view == MyPlanView.grace && end != null) {
          notice(s.myPlanGrace(end), ElsaNoticeKind.warning);
        }
        if (state.view == MyPlanView.ending && end != null) {
          notice(s.myPlanEnding(end), ElsaNoticeKind.warning);
        }
        children.add(header(planName));
        gap();
        children.add(rows());
        if (sub.method != null) {
          gap();
          children.add(_methodLink(context, updateMethod));
        }
      case MyPlanView.queuedPaid:
      case MyPlanView.queuedGift:
        final q = sub.queued!;
        if (end != null) {
          notice(
            state.view == MyPlanView.queuedPaid
                ? s.myPlanQueuedPaid(
                    end,
                    s.planLower(q.plan?.period ?? PlanPeriod.monthly),
                  )
                : s.myPlanQueuedGift(end, q.until),
          );
        }
        children.add(header(planName));
        gap();
        children.add(rows());
        if (state.view == MyPlanView.queuedPaid) {
          gap();
          children.add(
            Text(
              s.myPlanChangeLater,
              style: t.bodySm.copyWith(color: c.textSecondary),
            ),
          );
        }
    }

    if (state.canChangePlan) {
      gap(ElsaSpace.space6);
      children.add(
        ElsaButton(
          label: s.myPlanChangePlan,
          variant: ElsaButtonVariant.secondary,
          expand: true,
          onPressed: state.busy ? null : () => _changePlan(context),
        ),
      );
    }
    if (state.view == MyPlanView.ending) {
      gap(ElsaSpace.space2);
      children.add(ElsaButton(label: s.proRenew, expand: true, onPressed: buy));
    }
    if (state.canCancel && end != null) {
      gap(ElsaSpace.space2);
      children.add(
        ElsaButton(
          label: s.myPlanCancelRenewal,
          variant: ElsaButtonVariant.text,
          expand: true,
          loading: state.busy,
          onPressed: state.busy ? null : () => _cancel(context, end),
        ),
      );
      children.add(
        Text(
          s.myPlanCancelNote(end, sub.status == SubscriptionStatus.trial),
          textAlign: TextAlign.center,
          style: t.label.copyWith(color: c.textSecondary),
        ),
      );
    }

    gap(ElsaSpace.space8);
    children.add(
      ElsaListGroup(
        rows: [
          ElsaListRow(
            label: s.myPlanRedeem,
            value: '',
            onTap: () => nav.pushNamed(AppRoutes.redeemGift),
          ),
          ElsaListRow(
            label: s.myPlanRestore,
            value: '',
            onTap: () => nav.pushNamed(AppRoutes.restorePurchases),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  Widget _methodLink(BuildContext context, VoidCallback onTap) => Center(
    child: ElsaTextLink(
      label: context.strings.myPlanUpdateMethod,
      onPressed: onTap,
    ),
  );
}

/// Cambiar de plan (PAG-014): el plan del próximo cobro.
class _ChangePlanSheet extends StatelessWidget {
  const _ChangePlanSheet();

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final nav = Navigator.of(context);
    return BlocConsumer<MyPlanBloc, MyPlanState>(
      listenWhen: (a, b) =>
          a.doneId != b.doneId && b.done == MyPlanDone.planChanged,
      listener: (context, _) => nav.pop(),
      builder: (context, state) {
        final bloc = context.read<MyPlanBloc>();
        final sub = state.subscription;
        final plans = state.catalog?.plans ?? const <ProPlan>[];
        final at = sub?.nextChargeAt ?? sub?.endsAt;
        final current = state.nextPlan;
        final selected = state.catalog?.byId(state.selectedPlanId ?? '');
        final method = sub?.method?.label ?? s.proNoMethod;
        return ElsaModal(
          title: s.myPlanChangePlan,
          closeLabel: s.close,
          onClose: nav.pop,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (at != null)
                Text(
                  s.myPlanChangeBody(at),
                  style: t.bodySm.copyWith(color: c.textSecondary),
                ),
              const SizedBox(height: ElsaSpace.space4),
              ElsaPlanGrid(
                semanticLabel: s.myPlanChangePlan,
                options: [
                  for (final p in plans)
                    ElsaPlanOption(
                      name: p.id == current?.id
                          ? '${s.planName(p.period)} · ${s.myPlanYourCurrent}'
                          : s.planName(p.period),
                      price: p.price,
                      detail: s.planDetail(p),
                    ),
                ],
                selectedIndex: plans.indexWhere(
                  (p) => p.id == state.selectedPlanId,
                ),
                onSelected: state.busy
                    ? null
                    : (i) => bloc.add(MyPlanChangePlanSelected(plans[i].id)),
              ),
              if (at != null && selected != null) ...[
                const SizedBox(height: ElsaSpace.space3),
                Text(
                  s.myPlanNextChargeLine(at, selected.price),
                  style: t.bodySmMedium,
                ),
              ],
              if (state.failure == BillingFailureType.samePlan) ...[
                const SizedBox(height: ElsaSpace.space2),
                ElsaNotice(
                  message: s.myPlanSamePlan,
                  kind: ElsaNoticeKind.danger,
                ),
              ],
              if (selected != null) ...[
                const SizedBox(height: ElsaSpace.space3),
                ElsaCheckbox(
                  value: state.authorized,
                  onChanged: state.busy
                      ? null
                      : (v) => bloc.add(MyPlanChangePlanAuthorized(v)),
                  label: s.proAuthorize(s.planLower(selected.period), method),
                ),
              ],
            ],
          ),
          actions: [
            ElsaButton(
              label: selected == null
                  ? s.myPlanChangePlan
                  : s.myPlanChangeTo(s.planLower(selected.period)),
              expand: true,
              loading: state.busy,
              onPressed: state.authorized && !state.busy
                  ? () => bloc.add(const MyPlanChangePlanSubmitted())
                  : null,
            ),
          ],
        );
      },
    );
  }
}
