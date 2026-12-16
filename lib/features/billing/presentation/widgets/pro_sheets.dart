import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/pro_feature.dart';
import '../../domain/entities/pro_plan.dart';
import '../../domain/services/subscription_rules.dart';
import '../bloc/entitlements/entitlements_bloc.dart';
import 'billing_texts.dart';

enum _WallChoice { buy, seeAll, trial }

/// Abre la compra para [feature] y, al volver, dice si ya tiene Pro.
Future<bool> buyPro(BuildContext context, ProFeature feature) async {
  final entitlements = context.read<EntitlementsBloc>();
  await Navigator.of(context)
      .pushNamed(AppRoutes.checkout, arguments: CheckoutArgs(feature: feature));
  return entitlements.state.pro;
}

/// Abre la comparación de Pro (PAG-002) desde [feature].
Future<void> seeAllPro(BuildContext context, [ProFeature? feature]) =>
    Navigator.of(context)
        .pushNamed(AppRoutes.pro, arguments: ProArgs(feature: feature));

/// Muro de Pro (PAG-003) para una función bloqueada. «Quiero ser Pro» abre
/// la compra y, al volver, dice si la función ya quedó desbloqueada para
/// seguir donde iba. Con la prueba de 14 días disponible ofrece empezarla
/// sin tarjeta. Si ya es Pro y llegó al límite, solo avisa («Entendido»).
Future<bool> requestPro(BuildContext context, ProFeature feature) async {
  final entitlements = context.read<EntitlementsBloc>();
  final state = entitlements.state;
  final choice = await showElsaModal<_WallChoice>(
    context: context,
    builder: (_) => _ProWall(
      feature: feature,
      canBuy: !state.pro,
      trialAvailable: state.subscription?.trialAvailable ?? false,
    ),
  );
  if (!context.mounted || choice == null) return false;
  final nav = Navigator.of(context);
  switch (choice) {
    case _WallChoice.buy:
      await nav.pushNamed(
        AppRoutes.checkout,
        arguments: CheckoutArgs(feature: feature),
      );
    case _WallChoice.seeAll:
      await nav.pushNamed(AppRoutes.pro, arguments: ProArgs(feature: feature));
    case _WallChoice.trial:
      final errorId = entitlements.state.trialErrorId;
      final wait = entitlements.stream
          .firstWhere((s) => s.pro || s.trialErrorId != errorId)
          .timeout(const Duration(seconds: 15), onTimeout: () => state);
      entitlements.add(const EntitlementsTrialRequested());
      final after = await wait;
      if (!context.mounted) return after.pro;
      final s = context.strings;
      showElsaToast(
        context,
        message: after.pro ? s.proTrial14Started : s.proSaveFailed,
        status: after.pro ? ElsaStatus.success : ElsaStatus.danger,
      );
  }
  return entitlements.state.pro;
}

class _ProWall extends StatelessWidget {
  const _ProWall({
    required this.feature,
    required this.canBuy,
    required this.trialAvailable,
  });

  final ProFeature feature;
  final bool canBuy;
  final bool trialAvailable;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final nav = Navigator.of(context);
    if (canBuy && trialAvailable) {
      return ElsaModal(
        title: s.proTrial14Title,
        closeLabel: s.close,
        onClose: nav.pop,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElsaBadge(label: s.proBadge, status: ElsaStatus.success),
            const SizedBox(height: ElsaSpace.space3),
            Text(
              s.proTrial14Body,
              style: t.bodySm.copyWith(color: c.textSecondary),
            ),
          ],
        ),
        actions: [
          ElsaButton(
            label: s.proTrial14Start,
            expand: true,
            onPressed: () => nav.pop(_WallChoice.trial),
          ),
          ElsaButton(
            label: s.maybeLater,
            variant: ElsaButtonVariant.text,
            expand: true,
            onPressed: nav.pop,
          ),
        ],
      );
    }
    return ElsaModal(
      title: s.wallTitle(feature),
      closeLabel: s.close,
      onClose: nav.pop,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElsaBadge(label: s.proBadge, status: ElsaStatus.success),
          const SizedBox(height: ElsaSpace.space3),
          Text(
            s.wallMessage(feature),
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space4),
          ElsaListGroup(
            rows: [
              ElsaListRow(
                label: s.tierFreemium,
                value: s.rowFree(feature),
                maxLines: 2,
              ),
              ElsaListRow(
                label: s.tierPro,
                value: s.rowPro(feature),
                maxLines: 2,
              ),
            ],
          ),
        ],
      ),
      actions: canBuy
          ? [
              ElsaButton(
                label: s.wantPro,
                expand: true,
                onPressed: () => nav.pop(_WallChoice.buy),
              ),
              Center(
                child: ElsaLinkArrow(
                  label: s.seeAllPro,
                  onPressed: () => nav.pop(_WallChoice.seeAll),
                ),
              ),
              ElsaButton(
                label: s.maybeLater,
                variant: ElsaButtonVariant.text,
                expand: true,
                onPressed: nav.pop,
              ),
            ]
          : [ElsaButton(label: s.understood, expand: true, onPressed: nav.pop)],
    );
  }
}

enum _WindowChoice { buy, details }

/// Chip del plan (PAG-001): Freemium va a la comparación; en prueba, por
/// terminar o por renovarse abre la ventana; con Pro va a Mi plan
/// (propuesto).
Future<void> openPlanChip(BuildContext context) async {
  final state = context.read<EntitlementsBloc>().state;
  final nav = Navigator.of(context);
  final chip = state.chip;
  switch (chip.kind) {
    case PlanChipKind.wantPro:
      await nav.pushNamed(AppRoutes.pro);
      return;
    case PlanChipKind.pro:
      await nav.pushNamed(AppRoutes.myPlan);
      return;
    case PlanChipKind.trial:
    case PlanChipKind.ending:
    case PlanChipKind.renewing:
      final choice = await showElsaModal<_WindowChoice>(
        context: context,
        builder: (_) => _PlanWindow(chip: chip),
      );
      if (!context.mounted) return;
      if (choice == _WindowChoice.buy) {
        await nav.pushNamed(AppRoutes.checkout);
      } else if (choice == _WindowChoice.details) {
        await nav.pushNamed(AppRoutes.myPlan);
      }
  }
}

class _PlanWindow extends StatelessWidget {
  const _PlanWindow({required this.chip});

  final PlanChip chip;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final nav = Navigator.of(context);
    final days = chip.days;
    final (title, body) = switch (chip.kind) {
      PlanChipKind.trial => (s.proWindowTrialTitle(days), s.proWindowTrialBody),
      PlanChipKind.ending => (
        s.proWindowEndingTitle(days),
        s.proWindowEndingBody,
      ),
      _ => (s.proWindowRenewingTitle(days), s.proWindowRenewingBody),
    };
    final actions = switch (chip.kind) {
      PlanChipKind.trial => [
        ElsaButton(
          label: s.wantPro,
          expand: true,
          onPressed: () => nav.pop(_WindowChoice.buy),
        ),
        ElsaButton(
          label: s.proWindowKeepTrial(days),
          variant: ElsaButtonVariant.text,
          expand: true,
          onPressed: nav.pop,
        ),
      ],
      PlanChipKind.ending => [
        ElsaButton(
          label: s.proRenew,
          expand: true,
          onPressed: () => nav.pop(_WindowChoice.buy),
        ),
        ElsaButton(
          label: s.notNow,
          variant: ElsaButtonVariant.text,
          expand: true,
          onPressed: nav.pop,
        ),
      ],
      _ => [ElsaButton(label: s.understood, expand: true, onPressed: nav.pop)],
    };
    return ElsaModal(
      overline: s.proName,
      title: title,
      closeLabel: s.close,
      onClose: nav.pop,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(body, style: t.bodySm.copyWith(color: c.textSecondary)),
          const SizedBox(height: ElsaSpace.space4),
          ElsaBenefitList(items: proBenefits(s)),
        ],
      ),
      actions: actions,
    );
  }
}

/// Los cinco beneficios de ELSA Pro (PAG-002).
List<ElsaBenefit> proBenefits(AppStrings s) => [
  ElsaBenefit(title: s.proBenefitDate),
  ElsaBenefit(title: s.proBenefitAdaptive),
  ElsaBenefit(title: s.proBenefitCommunity),
  ElsaBenefit(title: s.proBenefitAccessible),
  ElsaBenefit(title: s.proBenefitAvailable),
];

/// «Te quedan 3 días de Pro · Elige tu plan» (PAG-001, en Inicio:
/// propuesto). Anual o mensual y «Continuar · $ 349.000» lleva a la compra
/// con ese plan.
class TrialEndingCard extends StatefulWidget {
  const TrialEndingCard({
    super.key,
    required this.days,
    required this.annual,
    required this.monthly,
  });

  final int days;

  /// (id, precio).
  final (String, String) annual;
  final (String, String) monthly;

  @override
  State<TrialEndingCard> createState() => _TrialEndingCardState();
}

class _TrialEndingCardState extends State<TrialEndingCard> {
  bool _annual = true;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final plan = _annual ? widget.annual : widget.monthly;
    return ElsaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaNotice(
            message: s.proTrialEndingTitle(widget.days),
            kind: ElsaNoticeKind.warning,
          ),
          const SizedBox(height: ElsaSpace.space3),
          Text(s.proChoosePlan, style: t.titleMd),
          const SizedBox(height: ElsaSpace.space2),
          ElsaSelectableCard(
            title: s.planAnnual,
            body: s.proPricePerYear(widget.annual.$2),
            selected: _annual,
            onTap: () => setState(() => _annual = true),
          ),
          const SizedBox(height: ElsaSpace.space2),
          ElsaSelectableCard(
            title: s.planMonthly,
            body: widget.monthly.$2,
            selected: !_annual,
            onTap: () => setState(() => _annual = false),
          ),
          const SizedBox(height: ElsaSpace.space3),
          ElsaButton(
            label: s.proContinuePrice(plan.$2),
            expand: true,
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.checkout,
              arguments: CheckoutArgs(planId: plan.$1),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lo de Pro que Inicio muestra arriba: el aviso de pago en validación
/// (PAG-010) y «Elige tu plan» en los últimos días de la prueba.
class ProHomeCards extends StatelessWidget {
  const ProHomeCards({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = context.watch<EntitlementsBloc>().state;
    final catalog = state.catalog;
    final annual = catalog?.byPeriod(PlanPeriod.annual);
    final monthly = catalog?.byPeriod(PlanPeriod.monthly);
    final cards = <Widget>[
      if (state.paymentPending)
        ElsaNotice(
          message: s.proPendingPaymentNotice,
          kind: ElsaNoticeKind.info,
        ),
      if (state.trialEnding && annual != null && monthly != null)
        TrialEndingCard(
          days: state.chip.days,
          annual: (annual.id, annual.price),
          monthly: (monthly.id, monthly.price),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards) ...[
          card,
          const SizedBox(height: ElsaSpace.space4),
        ],
      ],
    );
  }
}
