import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/training.dart';
import '../bloc/training_wizard/training_wizard_bloc.dart';
import 'onboarding_texts.dart';

/// Paso 3 · «Disponibilidad y calentamiento»: días L a D (chips separados
/// 6, repartiendo el ancho) y calentamiento de 10, 15 o 20 min. Bloques separados 12.
class WizardAvailabilityStep extends StatelessWidget {
  const WizardAvailabilityStep({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final state = context.watch<TrainingWizardBloc>().state;
    final bloc = context.read<TrainingWizardBloc>();
    final draft = state.draft;
    final error = s.onboardingError(state.daysError);
    final caps = t.labelCaps.copyWith(color: c.textSecondary);

    final blocks = <Widget>[
      Text(s.availabilityHint.toUpperCase(), style: caps),
      Row(
        children: [
          for (final day in Weekday.values) ...[
            if (day != Weekday.values.first)
              const SizedBox(width: ElsaSpace.space1_5),
            Expanded(
              child: Semantics(
                label: s.weekdayNames[day.index],
                selected: draft.days.contains(day),
                button: true,
                onTap: () => bloc.add(TrainingWizardDayToggled(day)),
                excludeSemantics: true,
                child: ElsaChip(
                  label: s.weekdayInitials[day.index],
                  selected: draft.days.contains(day),
                  fill: true,
                  dense: true,
                  onSelected: (_) => bloc.add(TrainingWizardDayToggled(day)),
                ),
              ),
            ),
          ],
        ],
      ),
      if (error != null)
        Text(error, style: t.bodySm.copyWith(color: c.statusDangerFg)),
      Text(s.warmUpLabel.toUpperCase(), style: caps),
      Row(
        children: [
          for (final minutes in warmUpOptions) ...[
            if (minutes != warmUpOptions.first)
              const SizedBox(width: ElsaSpace.space1_5),
            Expanded(
              child: ElsaChip(
                label: s.warmUpMinutes(minutes),
                selected: draft.warmUpMinutes == minutes,
                fill: true,
                onSelected: (_) =>
                    bloc.add(TrainingWizardWarmUpChanged(minutes)),
              ),
            ),
          ],
        ],
      ),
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
