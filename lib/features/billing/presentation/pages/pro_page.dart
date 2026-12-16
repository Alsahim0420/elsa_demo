import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/pro_feature.dart';
import '../../domain/services/subscription_rules.dart';
import '../bloc/entitlements/entitlements_bloc.dart';
import '../bloc/my_plan/my_plan_bloc.dart';
import '../widgets/billing_texts.dart';
import '../widgets/pro_sheets.dart';

/// Las funciones de PAG-002, en su orden.
const comparedFeatures = [
  ProFeature.trainingPlans,
  ProFeature.racePlans,
  ProFeature.instantFeedback,
  ProFeature.coachMessages,
  ProFeature.monthlyReport,
  ProFeature.nutritionCoach,
  ProFeature.clubs,
  ProFeature.races,
  ProFeature.events,
];

/// ELSA Pro · comparación Freemium y Pro (PAG-002). Si se llegó desde una
/// función bloqueada y se compra, vuelve a ella.
class ProPage extends StatelessWidget {
  const ProPage({super.key, required this.args, this.onToggleTheme});

  final ProArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<MyPlanBloc>()..add(const MyPlanStarted()),
    child: _ProView(args: args, onToggleTheme: onToggleTheme),
  );
}

class _ProView extends StatelessWidget {
  const _ProView({required this.args, this.onToggleTheme});

  final ProArgs args;
  final VoidCallback? onToggleTheme;

  Future<void> _buy(BuildContext context) async {
    final nav = Navigator.of(context);
    final entitlements = context.read<EntitlementsBloc>();
    await nav.pushNamed(
      AppRoutes.checkout,
      arguments: CheckoutArgs(feature: args.feature),
    );
    if (args.feature != null && entitlements.state.pro && nav.canPop()) {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final plan = context.watch<MyPlanBloc>().state;
    final trial =
        plan.view == MyPlanView.trial || plan.view == MyPlanView.trialWithPlan;
    final paying = plan.view != MyPlanView.freemium && !trial;
    final statusLine = trial
        ? s.proStatusTrial(plan.daysLeft)
        : paying
        ? s.proStatusPro
        : s.proStatusFreemium;
    final from = plan.catalog?.fromPerMonth;
    return ElsaPageScaffold(
      title: s.proName,
      onToggleTheme: onToggleTheme,
      actions: [
        if (!paying)
          ElsaButton(
            label: s.wantPro,
            expand: true,
            onPressed: () => _buy(context),
          ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.proHeadline, style: t.titleSection),
          const SizedBox(height: ElsaSpace.space2),
          Align(
            alignment: Alignment.centerLeft,
            child: ElsaBadge(
              label: statusLine,
              status: paying || trial ? ElsaStatus.success : ElsaStatus.info,
            ),
          ),
          const SizedBox(height: ElsaSpace.space5),
          ElsaBenefitList(items: proBenefits(s)),
          const SizedBox(height: ElsaSpace.space6),
          ElsaTierComparison(
            title: s.proCompareTitle,
            freeLabel: s.tierFreemium,
            proLabel: s.tierPro,
            rows: [
              for (final f in comparedFeatures)
                ElsaTierRow(
                  title: s.rowTitle(f),
                  free: s.rowFree(f),
                  pro: s.rowPro(f),
                  freeNote: f == ProFeature.nutritionCoach
                      ? s.proNutritionFreeNote
                      : null,
                ),
            ],
          ),
          const SizedBox(height: ElsaSpace.space6),
          ElsaComparisonCard(
            title: s.proFreeForAllTitle,
            items: [for (final b in s.proFreeForAll) ElsaBenefit(title: b)],
          ),
          if (from != null && !paying) ...[
            const SizedBox(height: ElsaSpace.space4),
            Text(
              s.proFromPerMonth(from),
              textAlign: TextAlign.center,
              style: t.bodySm.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
