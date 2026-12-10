import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/training_wizard/training_wizard_bloc.dart';

/// Resumen · «Tu plan personalizado, creado por ELSA». Filas label 12/500 +
/// valor 14/600 verde (separación 4), filas separadas 12. Mientras se crea
/// el plan: esqueletos y «Estamos armando tu plan…».
class WizardSummaryStep extends StatelessWidget {
  const WizardSummaryStep({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = context.watch<TrainingWizardBloc>().state;
    final plan = state.plan;
    final loading = state.status == TrainingWizardStatus.creatingPlan;

    final rows = [
      _SummaryRow(label: s.summaryGoal, value: plan?.goalName),
      _SummaryRow(
        label: s.summaryDaysPerWeek,
        value: plan?.daysPerWeek.toString(),
      ),
      _SummaryRow(
        label: s.summaryWeeklyHours,
        value: plan == null ? null : s.hours(plan.weeklyHours),
      ),
      _SummaryRow(
        label: s.summaryFtp,
        value: plan == null ? null : s.watts(plan.initialFtpWatts),
      ),
      if (loading)
        ElsaNotice(kind: ElsaNoticeKind.info, message: s.planBuilding),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: ElsaSpace.space3),
          rows[i],
        ],
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;

  /// `null` mientras se crea el plan.
  final String? value;

  @override
  Widget build(BuildContext context) {
    final t = context.elsaText;
    final c = context.elsaColors;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.labelMedium),
          const SizedBox(height: ElsaSpace.space1),
          if (value == null)
            const ElsaSkeleton(width: 96, height: 18)
          else
            Text(value!, style: t.bodySmSemibold.copyWith(color: c.textBrand)),
        ],
      ),
    );
  }
}
