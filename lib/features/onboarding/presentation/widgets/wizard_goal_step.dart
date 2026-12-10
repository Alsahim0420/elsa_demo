import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/training.dart';
import '../bloc/training_wizard/training_wizard_bloc.dart';
import 'onboarding_texts.dart';

/// Paso 1 · «Tu deporte»: deporte, intención (rejilla de 2 columnas) y
/// objetivo del catálogo. Bloques separados 12.
class WizardGoalStep extends StatelessWidget {
  const WizardGoalStep({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final state = context.watch<TrainingWizardBloc>().state;
    final bloc = context.read<TrainingWizardBloc>();
    final draft = state.draft;

    Widget intent(TrainingIntent i) => Expanded(
      child: ElsaSelectableCard(
        title: s.intentName(i),
        selected: draft.intent == i,
        onTap: () => bloc.add(TrainingWizardIntentChanged(i)),
      ),
    );

    final error = s.onboardingError(state.goalError);
    final blocks = <Widget>[
      ElsaSegmented<Sport>(
        options: s.sportOptions,
        selected: draft.sport,
        semanticLabel: s.sportLabel,
        onChanged: (v) => bloc.add(TrainingWizardSportChanged(v)),
      ),
      Text(
        s.intentLabel.toUpperCase(),
        style: t.labelCaps.copyWith(color: c.textSecondary),
      ),
      Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              intent(TrainingIntent.race),
              const SizedBox(width: ElsaSpace.space2),
              intent(TrainingIntent.iconicClimb),
            ],
          ),
          const SizedBox(height: ElsaSpace.space2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              intent(TrainingIntent.improveSkill),
              const SizedBox(width: ElsaSpace.space2),
              intent(TrainingIntent.keepFit),
            ],
          ),
        ],
      ),
      if (state.goalsLoading)
        for (var i = 0; i < 2; i++)
          const ElsaSkeleton(height: 96, borderRadius: ElsaRadius.mdAll),
      if (state.goalsFailure != null) ...[
        ElsaNotice(
          kind: ElsaNoticeKind.danger,
          message: s.onboardingFailure(state.goalsFailure!),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ElsaTextLink(
            label: s.retry,
            onPressed: () => bloc.add(const TrainingWizardGoalsRetried()),
          ),
        ),
      ],
      if (!state.goalsLoading)
        for (final goal in state.goals)
          ElsaSelectableMediaCard(
            title: goal.name,
            body: goal.description,
            selected: draft.goalId == goal.id,
            onTap: () => bloc.add(TrainingWizardGoalSelected(goal)),
          ),
      if (error != null)
        Text(error, style: t.bodySm.copyWith(color: c.statusDangerFg)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: ElsaSpace.space3),
          blocks[i],
        ],
      ],
    );
  }
}
