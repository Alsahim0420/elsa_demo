import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/payment.dart';
import '../../domain/entities/pro_plan.dart';
import '../bloc/checkout/checkout_bloc.dart';
import '../widgets/billing_texts.dart';

/// La compra de Pro (PAG-006 a PAG-012). La flecha atrás vuelve al paso
/// anterior; al terminar, «Continuar» regresa a la función que se quiso
/// usar o «Volver al inicio».
class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key, required this.args});

  final CheckoutArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<CheckoutBloc>()
          ..add(CheckoutStarted(mode: args.mode, planId: args.planId)),
    child: _CheckoutView(args: args),
  );
}

class _CheckoutView extends StatelessWidget {
  const _CheckoutView({required this.args});

  final CheckoutArgs args;

  void _leave(BuildContext context) {
    final nav = Navigator.of(context);
    if (args.feature != null) {
      nav.pop();
      return;
    }
    nav.popUntil((r) => r.settings.name == AppRoutes.home || r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocConsumer<CheckoutBloc, CheckoutState>(
      listenWhen: (a, b) => a.noticeId != b.noticeId,
      listener: (context, state) {
        final message = switch (state.notice) {
          CheckoutNotice.nequiPending => s.proNequiStillPending,
          CheckoutNotice.priceChanged => s.proPriceChanged,
          CheckoutNotice.gatewayFailed => s.proGatewayFailed,
          CheckoutNotice.offline => s.proOffline,
          CheckoutNotice.samePlan => s.myPlanSamePlan,
          CheckoutNotice.saveFailed => s.proSaveFailed,
          CheckoutNotice.none => null,
        };
        if (message == null) return;
        showElsaToast(
          context,
          message: message,
          status: state.notice == CheckoutNotice.nequiPending
              ? ElsaStatus.warning
              : ElsaStatus.danger,
        );
      },
      builder: (context, state) {
        final bloc = context.read<CheckoutBloc>();
        final atStart =
            state.status != CheckoutStatus.ready ||
            state.step == state.firstStep ||
            state.step == CheckoutStep.result;
        final title = switch (state.step) {
          _ when state.status != CheckoutStatus.ready => s.proCheckoutTitle,
          CheckoutStep.choose => s.proChooseHowTitle,
          CheckoutStep.plan when state.extending => s.proExtendTitle,
          CheckoutStep.plan => s.proChoosePlanTitle,
          CheckoutStep.method || CheckoutStep.nequiWaiting => s.proMethodTitle,
          CheckoutStep.review => s.proReviewTitle,
          CheckoutStep.result => s.proCheckoutTitle,
        };
        return PopScope(
          canPop: atStart && !state.busy,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !state.busy) bloc.add(const CheckoutBack());
          },
          child: ElsaPageScaffold(
            title: title,
            actions: _actions(context, state),
            body: switch (state.status) {
              CheckoutStatus.loading => const _Loading(),
              CheckoutStatus.failure => ElsaScreenState(
                kind: ElsaScreenStateKind.error,
                title: s.proSaveFailed,
                message: s.proGatewayFailed,
                actionLabel: s.retry,
                onAction: () => bloc.add(const CheckoutRetried()),
              ),
              CheckoutStatus.ready => _StepBody(
                state: state,
                onLeave: () => _leave(context),
                fromFeature: args.feature != null,
              ),
            },
          ),
        );
      },
    );
  }

  List<Widget> _actions(BuildContext context, CheckoutState state) {
    final s = context.strings;
    final bloc = context.read<CheckoutBloc>();
    void next() => bloc.add(const CheckoutContinued());
    if (state.status != CheckoutStatus.ready) return const [];
    final plan = state.plan;
    switch (state.step) {
      case CheckoutStep.choose:
        return [
          ElsaButton(label: s.continueLabel, expand: true, onPressed: next),
        ];
      case CheckoutStep.plan:
        final label = state.usd
            ? s.proGoToPayment
            : state.freeToday
            ? s.proActivate
            : state.extending
            ? s.proExtendAction
            : plan == null
            ? s.continueLabel
            : s.proContinueWithPrice(
                state.priceToday ?? plan.price,
                s.planUnit(plan.period),
              );
        final enabled =
            !state.extending || state.method == null || state.authorized;
        return [
          ElsaButton(
            label: label,
            expand: true,
            loading: state.busy,
            onPressed: enabled && !state.busy ? next : null,
          ),
        ];
      case CheckoutStep.method:
        if (state.contractsStatus != CheckoutStatus.ready) return const [];
        return [
          ElsaButton(
            label: state.methodKind == PaymentMethodKind.card
                ? s.proRegisterCard
                : s.proSendToNequi,
            expand: true,
            loading: state.busy,
            onPressed: state.accepted && !state.busy ? next : null,
          ),
        ];
      case CheckoutStep.nequiWaiting:
        return [
          ElsaButton(
            label: s.proNequiApproved,
            expand: true,
            loading: state.busy,
            onPressed: state.busy ? null : next,
          ),
          ElsaButton(
            label: s.proUseOtherMethod,
            variant: ElsaButtonVariant.text,
            expand: true,
            onPressed: state.busy ? null : () => bloc.add(const CheckoutBack()),
          ),
        ];
      case CheckoutStep.review:
        final needsAuth = state.mode == CheckoutMode.subscribe;
        return [
          ElsaButton(
            label: s.proPay(state.priceToday ?? plan?.price ?? ''),
            expand: true,
            loading: state.busy,
            onPressed: (!needsAuth || state.authorized) && !state.busy
                ? next
                : null,
          ),
        ];
      case CheckoutStep.result:
        return const [];
    }
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ElsaSkeleton(height: 20, width: 120),
      SizedBox(height: ElsaSpace.space4),
      ElsaSkeleton(height: 96),
      SizedBox(height: ElsaSpace.space2),
      ElsaSkeleton(height: 96),
    ],
  );
}

class _StepBody extends StatelessWidget {
  const _StepBody({
    required this.state,
    required this.onLeave,
    required this.fromFeature,
  });

  final CheckoutState state;
  final VoidCallback onLeave;
  final bool fromFeature;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final body = switch (state.step) {
      CheckoutStep.choose => _ChooseStep(state: state),
      CheckoutStep.plan => _PlanStep(state: state),
      CheckoutStep.method => _MethodStep(state: state),
      CheckoutStep.nequiWaiting => _NequiWaiting(state: state),
      CheckoutStep.review => _ReviewStep(state: state),
      CheckoutStep.result => _ResultStep(
        state: state,
        onLeave: onLeave,
        fromFeature: fromFeature,
      ),
    };
    if (state.step == CheckoutStep.result) return body;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.proStep(state.stepNumber, state.totalSteps).toUpperCase(),
          style: t.labelCaps.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: ElsaSpace.space3),
        body,
      ],
    );
  }
}

class _ChooseStep extends StatelessWidget {
  const _ChooseStep({required this.state});

  final CheckoutState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<CheckoutBloc>();
    final sub = state.subscription;
    final first = state.canExtend
        ? (CheckoutMode.extendTrial, s.proOptionExtend, s.proOptionExtendBody)
        : (
            CheckoutMode.subscribe,
            s.proOptionSubscribe,
            s.proOptionSubscribeBody,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.canExtend && sub != null) ...[
          ElsaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.proTrialDaysTitle, style: t.titleMd),
                const SizedBox(height: ElsaSpace.space1),
                Text(
                  s.proTrialDaysUsed(sub.trialDaysUsed, sub.trialDaysTotal),
                  style: t.bodySm.copyWith(color: c.textSecondary),
                ),
                Text(
                  s.proTrialDaysLeft(sub.trialDaysTotal - sub.trialDaysUsed),
                  style: t.bodySmMedium.copyWith(color: c.textBrand),
                ),
              ],
            ),
          ),
          const SizedBox(height: ElsaSpace.space4),
        ],
        ElsaSelectableCard(
          title: first.$2,
          body: first.$3,
          selected: state.chosen == first.$1,
          onTap: () => bloc.add(CheckoutModeChosen(first.$1)),
        ),
        const SizedBox(height: ElsaSpace.space2),
        ElsaSelectableCard(
          title: s.proOptionOneTime,
          body: s.proOptionOneTimeBody,
          selected: state.chosen == CheckoutMode.oneTime,
          onTap: () => bloc.add(const CheckoutModeChosen(CheckoutMode.oneTime)),
        ),
      ],
    );
  }
}

class _PlanStep extends StatelessWidget {
  const _PlanStep({required this.state});

  final CheckoutState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<CheckoutBloc>();
    final plans = state.catalog?.plans ?? const <ProPlan>[];
    final plan = state.plan;
    final ext = state.subscription?.extension;
    final fromChoose = state.firstStep == CheckoutStep.choose;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (fromChoose && state.mode != CheckoutMode.subscribe) ...[
          ElsaListGroup(
            rows: [
              ElsaListRow(
                label: state.extending ? s.proOptionExtend : s.proOptionOneTime,
                value: s.proChange,
                onTap: state.busy ? null : () => bloc.add(const CheckoutBack()),
              ),
            ],
          ),
          const SizedBox(height: ElsaSpace.space4),
        ],
        if (state.extending && ext != null) ...[
          Text(
            ext.giftValid
                ? s.proExtendHeadlineGift
                : s.proExtendHeadlineExpired,
            style: t.titleSection,
          ),
          const SizedBox(height: ElsaSpace.space4),
          Text(s.proWhichPlan, style: t.titleMd),
          const SizedBox(height: ElsaSpace.space2),
        ],
        if (state.usd) ...[
          ElsaNotice(message: s.proUsdNotice, kind: ElsaNoticeKind.info),
          const SizedBox(height: ElsaSpace.space4),
        ],
        ElsaPlanGrid(
          semanticLabel: s.proChoosePlanTitle,
          options: [
            for (final p in plans)
              ElsaPlanOption(
                name: s.planName(p.period),
                price: p.price,
                detail: s.planDetail(p),
              ),
          ],
          selectedIndex: plans.indexWhere((p) => p.id == state.planId),
          onSelected: state.busy
              ? null
              : (i) => bloc.add(CheckoutPlanSelected(plans[i].id)),
        ),
        const SizedBox(height: ElsaSpace.space4),
        if (state.extending && ext != null && plan != null) ...[
          Text(
            s.proExtendTerms(
              ext.endsAt,
              ext.chargeFrom,
              plan.price,
              s.planLower(plan.period),
              s.planUnit(plan.period),
            ),
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaListGroup(
            title: s.proWhichMethod,
            rows: [
              ElsaListRow(
                label: s.proSummaryMethod,
                value: state.method == null
                    ? s.proNoMethod
                    : '${state.method!.label} · ${s.proChange}',
                onTap: state.busy
                    ? null
                    : () => bloc.add(const CheckoutMethodRequested()),
              ),
            ],
          ),
          if (state.method != null) ...[
            const SizedBox(height: ElsaSpace.space4),
            ElsaCheckbox(
              value: state.authorized,
              onChanged: state.busy
                  ? null
                  : (v) => bloc.add(CheckoutAuthorizeChanged(v)),
              label: s.proExtendAccept(
                plan.price,
                s.planUnit(plan.period),
                state.method!.label,
              ),
            ),
          ],
        ] else if (!state.extending) ...[
          _CodeSection(state: state),
          if (state.freeToday) ...[
            const SizedBox(height: ElsaSpace.space4),
            ElsaHighlightNotice(
              title: s.proNoPaymentToday,
              message: s.proNoPaymentTodayBody,
            ),
          ],
          const SizedBox(height: ElsaSpace.space4),
          if (state.mode == CheckoutMode.oneTime)
            Text(
              s.proOneTimeNote,
              textAlign: TextAlign.center,
              style: t.bodySm.copyWith(color: c.textSecondary),
            )
          else
            _Legal(),
        ],
      ],
    );
  }
}

/// «Cancelas cuando quieras» y los textos legales (propuestos).
class _Legal extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.proCancelAnytime,
          textAlign: TextAlign.center,
          style: t.bodySmMedium,
        ),
        const SizedBox(height: ElsaSpace.space2),
        for (final line in s.proLegal)
          Padding(
            padding: const EdgeInsets.only(bottom: ElsaSpace.space1),
            child: Text(line, style: t.label.copyWith(color: c.textSecondary)),
          ),
      ],
    );
  }
}

class _CodeSection extends StatelessWidget {
  const _CodeSection({required this.state});

  final CheckoutState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final bloc = context.read<CheckoutBloc>();
    final quote = state.quote;
    if (quote != null && quote.planId == state.planId) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaListGroup(
            rows: [
              ElsaListRow(
                label: s.proCodeApplied(quote.code),
                value: s.proRemoveCode,
                onTap: state.busy
                    ? null
                    : () => bloc.add(const CheckoutCodeRemoved()),
              ),
            ],
          ),
          if (!quote.free) ...[
            const SizedBox(height: ElsaSpace.space2),
            Text(
              s.proPriceTodayWithCode(quote.priceToday),
              style: t.bodySmSemibold.copyWith(
                color: context.elsaColors.textBrand,
              ),
            ),
          ],
        ],
      );
    }
    if (!state.codeOpen) {
      return Center(
        child: ElsaTextLink(
          label: s.proHaveCode,
          onPressed: () => bloc.add(const CheckoutCodeOpened()),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: ElsaTextField(
            label: s.proCodeLabel,
            errorText: state.codeError ? s.proCodeInvalid : null,
            textInputAction: TextInputAction.done,
            onChanged: (v) => bloc.add(CheckoutCodeChanged(v)),
            onSubmitted: (_) => bloc.add(const CheckoutCodeApplied()),
          ),
        ),
        const SizedBox(width: ElsaSpace.space2),
        Padding(
          padding: EdgeInsets.only(
            bottom: state.codeError ? ElsaSpace.space6 : 0,
          ),
          child: ElsaButton(
            label: s.proApplyCode,
            variant: ElsaButtonVariant.secondary,
            loading: state.applyingCode,
            onPressed: state.code.trim().isEmpty || state.applyingCode
                ? null
                : () => bloc.add(const CheckoutCodeApplied()),
          ),
        ),
      ],
    );
  }
}

class _MethodStep extends StatefulWidget {
  const _MethodStep({required this.state});

  final CheckoutState state;

  @override
  State<_MethodStep> createState() => _MethodStepState();
}

class _MethodStepState extends State<_MethodStep> {
  // Lo escrito vive solo en la pantalla y en el bloc mientras se registra:
  // nunca se guarda.
  late final _number = TextEditingController(text: widget.state.card.number);
  late final _holder = TextEditingController(text: widget.state.card.holder);
  late final _expiry = TextEditingController(text: widget.state.card.expiry);
  late final _cvc = TextEditingController(text: widget.state.card.cvc);
  late final _phone = TextEditingController(text: widget.state.phone);

  @override
  void didUpdateWidget(covariant _MethodStep old) {
    super.didUpdateWidget(old);
    final card = widget.state.card;
    if (card.number.isEmpty && _number.text.isNotEmpty) {
      for (final c in [_number, _holder, _expiry, _cvc]) {
        c.clear();
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_number, _holder, _expiry, _cvc, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<CheckoutBloc>();
    if (state.contractsStatus == CheckoutStatus.loading) {
      return const _Loading();
    }
    if (state.contractsStatus == CheckoutStatus.failure) {
      return ElsaScreenState(
        kind: ElsaScreenStateKind.error,
        title: s.proMethodTitle,
        message: s.proContractsError,
        actionLabel: s.retry,
        onAction: () => bloc.add(const CheckoutMethodRequested()),
      );
    }
    final errors = state.showErrors ? state.cardErrors : const {};
    final card = state.methodKind == PaymentMethodKind.card;
    final enabled = !state.busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaSegmented<PaymentMethodKind>(
          semanticLabel: s.proMethodTitle,
          options: {
            PaymentMethodKind.card: s.proMethodCard,
            PaymentMethodKind.nequi: s.proMethodNequi,
          },
          selected: state.methodKind,
          onChanged: enabled
              ? (k) => bloc.add(CheckoutMethodTabChanged(k))
              : null,
        ),
        const SizedBox(height: ElsaSpace.space4),
        if (card) ...[
          ElsaTextField(
            label: s.proCardNumber,
            controller: _number,
            enabled: enabled,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.creditCardNumber],
            inputFormatters: const [ElsaDigitsMask('#### #### #### #### ###')],
            errorText: s.fieldError(errors['number']),
            onChanged: (v) => bloc.add(CheckoutCardChanged(number: v)),
          ),
          const SizedBox(height: ElsaSpace.space3),
          ElsaTextField(
            label: s.proCardHolder,
            controller: _holder,
            enabled: enabled,
            autofillHints: const [AutofillHints.creditCardName],
            errorText: s.fieldError(errors['holder']),
            onChanged: (v) => bloc.add(CheckoutCardChanged(holder: v)),
          ),
          const SizedBox(height: ElsaSpace.space3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ElsaTextField(
                  label: s.proCardExpiry,
                  placeholder: s.proCardExpiryHint,
                  controller: _expiry,
                  enabled: enabled,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [ElsaDigitsMask('##/##')],
                  errorText: s.fieldError(errors['expiry']),
                  onChanged: (v) => bloc.add(CheckoutCardChanged(expiry: v)),
                ),
              ),
              const SizedBox(width: ElsaSpace.space3),
              Expanded(
                child: ElsaTextField(
                  label: s.proCardCvc,
                  controller: _cvc,
                  enabled: enabled,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  errorText: s.fieldError(errors['cvc']),
                  onChanged: (v) => bloc.add(CheckoutCardChanged(cvc: v)),
                ),
              ),
            ],
          ),
          const SizedBox(height: ElsaSpace.space3),
          ElsaNotice(message: s.proCardNotice, kind: ElsaNoticeKind.info),
        ] else ...[
          ElsaTextField(
            label: s.proNequiNumber,
            placeholder: '300 123 4567',
            controller: _phone,
            enabled: enabled,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            inputFormatters: const [ElsaDigitsMask('### ### ####')],
            errorText: state.showErrors ? s.fieldError(state.phoneError) : null,
            onChanged: (v) => bloc.add(CheckoutPhoneChanged(v)),
          ),
          const SizedBox(height: ElsaSpace.space1),
          Text(s.proNequiHint, style: t.label.copyWith(color: c.textSecondary)),
        ],
        const SizedBox(height: ElsaSpace.space4),
        ElsaCheckbox(
          value: state.accepted,
          onChanged: enabled ? (v) => bloc.add(CheckoutAcceptChanged(v)) : null,
          label: '${s.proAcceptPrefix} ${s.proRegulation} · ${s.proDataPolicy}',
        ),
        const SizedBox(height: ElsaSpace.space3),
        Text(
          '${s.proProcessedBy} ${state.contracts?.processor ?? ''}',
          textAlign: TextAlign.center,
          style: t.label.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

class _NequiWaiting extends StatelessWidget {
  const _NequiWaiting({required this.state});

  final CheckoutState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.proNequiWaitTitle, style: t.titleSection),
        const SizedBox(height: ElsaSpace.space2),
        Text(
          s.proNequiWaitBody,
          style: t.bodySm.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: ElsaSpace.space6),
        ElsaNumberedSteps(steps: s.proNequiSteps),
      ],
    );
  }
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({required this.state});

  final CheckoutState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final bloc = context.read<CheckoutBloc>();
    final plan = state.plan;
    if (plan == null) return const SizedBox.shrink();
    final today = state.priceToday ?? plan.price;
    final method = s.methodLabel(state.method);
    final subscribe = state.mode == CheckoutMode.subscribe;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaListGroup(
          rows: [
            ElsaListRow(
              label: s.proSummaryPlan,
              value: '${s.proName} · ${s.planName(plan.period)}',
              onTap: state.busy ? null : () => bloc.add(const CheckoutBack()),
            ),
            ElsaListRow(
              label: s.proSummaryMethod,
              value: method,
              onTap: state.busy
                  ? null
                  : () => bloc.add(const CheckoutMethodRequested()),
            ),
            ElsaListRow(
              label: s.proSummaryMembership(s.planLower(plan.period)),
              value: plan.price,
            ),
            ElsaListRow(label: s.proSummaryToday, value: today),
          ],
        ),
        const SizedBox(height: ElsaSpace.space4),
        if (subscribe) ...[
          Text(
            s.proRenewsFor(plan.price, plan.days),
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space3),
          ElsaCheckbox(
            value: state.authorized,
            onChanged: state.busy
                ? null
                : (v) => bloc.add(CheckoutAuthorizeChanged(v)),
            label: s.proAuthorize(s.planLower(plan.period), method),
          ),
        ] else
          Text(
            s.proOneTimeNote,
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
        const SizedBox(height: ElsaSpace.space3),
        Text(
          '${s.proSecurePayment} ${state.contracts?.processor ?? 'Wompi'}',
          textAlign: TextAlign.center,
          style: t.label.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

class _ResultStep extends StatelessWidget {
  const _ResultStep({
    required this.state,
    required this.onLeave,
    required this.fromFeature,
  });

  final CheckoutState state;
  final VoidCallback onLeave;
  final bool fromFeature;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final bloc = context.read<CheckoutBloc>();
    if (state.verifying) {
      return Column(
        children: [
          const SizedBox(height: ElsaSpace.space12),
          const ElsaLoadingElsa(),
          const SizedBox(height: ElsaSpace.space4),
          Text(s.proVerifying, style: t.bodyMd, textAlign: TextAlign.center),
        ],
      );
    }
    final plan = state.plan;
    final planLower = plan == null ? '' : s.planLower(plan.period);
    final leaveLabel = fromFeature ? s.continueLabel : s.proBackHome;
    final oneTime = state.mode == CheckoutMode.oneTime || state.usd;
    void retry() => bloc.add(const CheckoutMethodRequested());
    return switch (state.outcome) {
      PurchaseOutcome.active => ElsaScreenState(
        kind: ElsaScreenStateKind.success,
        title: state.mode == CheckoutMode.updateMethod
            ? s.proResultMethodUpdated
            : s.proResultActiveTitle,
        message: state.mode == CheckoutMode.updateMethod
            ? ''
            : oneTime
            ? s.proResultActiveOneTime(planLower)
            : state.extending
            ? s.myPlanTrialExtended(
                state.subscription?.extension?.endsAt ?? DateTime.now(),
              )
            : s.proResultActiveBody,
        actionLabel: leaveLabel,
        onAction: onLeave,
      ),
      PurchaseOutcome.queued => ElsaScreenState(
        kind: ElsaScreenStateKind.success,
        title: s.proResultQueuedTitle,
        message: s.proResultQueuedBody,
        actionLabel: leaveLabel,
        onAction: onLeave,
      ),
      PurchaseOutcome.validating => ElsaScreenState(
        kind: ElsaScreenStateKind.empty,
        icon: ElsaIcons.info,
        title: s.proResultValidatingTitle,
        message: s.proResultValidatingBody(planLower),
        actionLabel: s.proBackHome,
        onAction: onLeave,
      ),
      PurchaseOutcome.declined => ElsaScreenState(
        kind: ElsaScreenStateKind.error,
        title: oneTime ? s.proResultFailedTitle : s.proResultDeclinedTitle,
        message: oneTime ? s.proResultFailedBody : s.proResultDeclinedBody,
        actionLabel: oneTime ? s.proTryAgain : s.proTryOtherMethod,
        onAction: retry,
        secondaryLabel: s.proBackHome,
        onSecondary: onLeave,
      ),
      PurchaseOutcome.cancelled || null => ElsaScreenState(
        kind: ElsaScreenStateKind.empty,
        title: s.proResultCancelledTitle,
        message: s.proResultCancelledBody,
        actionLabel: s.proTryAgain,
        onAction: retry,
        secondaryLabel: s.proBackHome,
        onSecondary: onLeave,
      ),
    };
  }
}
