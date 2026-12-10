import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/basic_profile.dart';
import '../bloc/training_wizard/training_wizard_bloc.dart';
import 'birth_date_picker.dart';
import 'onboarding_texts.dart';
import 'weight_height_fields.dart';

/// Paso 2 · «Cuéntanos de ti»: acordeones Nivel, Peso y estatura, Fecha de
/// nacimiento (separación 12). Cada sección abierta termina con «Listo».
class WizardAboutYouStep extends StatelessWidget {
  const WizardAboutYouStep({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = context.watch<TrainingWizardBloc>().state;
    final bloc = context.read<TrainingWizardBloc>();

    Widget section(AboutYouSection section, String title, Widget child) =>
        ElsaAccordion(
          title: title,
          expanded:
              state.openSection == section || state.sectionHasError(section),
          onToggle: () => bloc.add(TrainingWizardSectionToggled(section)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              child,
              const SizedBox(height: ElsaSpace.space3),
              ElsaButton(
                label: s.done,
                variant: ElsaButtonVariant.outlineNeutral,
                expand: true,
                onPressed: () => bloc.add(TrainingWizardSectionDone(section)),
              ),
            ],
          ),
        );

    final levelError = s.onboardingError(state.levelError);
    final sections = [
      section(
        AboutYouSection.level,
        s.aboutYouLevel,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElsaOptionGroup<SportLevel>(
              options: s.levelOptions,
              selected: state.level,
              semanticLabel: s.levelLabel,
              onChanged: (v) => bloc.add(TrainingWizardLevelChanged(v)),
            ),
            if (levelError != null) ...[
              const SizedBox(height: ElsaSpace.space2),
              Text(
                levelError,
                style: context.elsaText.bodySm.copyWith(
                  color: context.elsaColors.statusDangerFg,
                ),
              ),
            ],
          ],
        ),
      ),
      section(
        AboutYouSection.weightHeight,
        s.aboutYouWeightHeight,
        WeightHeightFields(
          weight: state.weight,
          height: state.height,
          weightError: s.onboardingError(state.weightError),
          heightError: s.onboardingError(state.heightError),
          onWeightChanged: (v) => bloc.add(TrainingWizardWeightChanged(v)),
          onHeightChanged: (v) => bloc.add(TrainingWizardHeightChanged(v)),
        ),
      ),
      section(
        AboutYouSection.birthDate,
        s.aboutYouBirthDate,
        BirthDatePicker(
          value: state.birthDate,
          today: state.today,
          errorText: s.onboardingError(state.birthDateError),
          onChanged: (v) => bloc.add(TrainingWizardBirthDateChanged(v)),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) const SizedBox(height: ElsaSpace.space3),
          sections[i],
        ],
      ],
    );
  }
}
