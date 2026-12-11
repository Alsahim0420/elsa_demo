import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/nutrition/nutrition_bloc.dart';
import '../bloc/profile_form_status.dart';
import '../widgets/profile_field.dart';
import '../widgets/profile_form_scaffold.dart';
import '../widgets/profile_texts.dart';

/// `PER-016 · Nutrición`. El peso y la altura son los del perfil: el plan,
/// los objetivos y el seguimiento los leen de aquí.
class NutritionPage extends StatelessWidget {
  const NutritionPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<NutritionBloc>()..add(const NutritionStarted()),
    child: _NutritionView(onToggleTheme: onToggleTheme),
  );
}

class _NutritionView extends StatelessWidget {
  const _NutritionView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<NutritionBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<NutritionBloc, NutritionState>(
          listenWhen: (a, b) =>
              a.status != b.status && b.status == ProfileFormStatus.saved,
          listener: (context, state) => popWithOutcome(context, state.outcome),
        ),
        BlocListener<NutritionBloc, NutritionState>(
          listenWhen: (a, b) => a.saveFailedId != b.saveFailedId,
          listener: (context, _) => showSaveError(context),
        ),
      ],
      child: BlocBuilder<NutritionBloc, NutritionState>(
        builder: (context, state) {
          final f = state.form;
          void edit(NutritionForm form) => bloc.add(NutritionEdited(form));
          final toTarget = f.toTarget;
          return ProfileFormScaffold(
            title: s.profileNutritionTitle,
            status: state.status,
            dirty: state.isDirty,
            saveLabel: s.saveChanges,
            onToggleTheme: onToggleTheme,
            onRetry: () => bloc.add(const NutritionStarted()),
            onSave: () => bloc.add(const NutritionSubmitted()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileField(
                  label: s.weightLabel,
                  value: f.weight,
                  keyboardType: ProfileField.decimal,
                  inputFormatters: ProfileField.decimalFormatters,
                  errorText: profileErrorText(s, state.weightError),
                  onChanged: (v) => edit(f.copyWith(weight: v)),
                ),
                const ProfileGap(),
                ProfileField(
                  label: s.targetWeightLabel,
                  value: f.targetWeight,
                  keyboardType: ProfileField.decimal,
                  inputFormatters: ProfileField.decimalFormatters,
                  errorText: profileErrorText(s, state.targetWeightError),
                  onChanged: (v) => edit(f.copyWith(targetWeight: v)),
                ),
                if (toTarget != null) ...[
                  const SizedBox(height: ElsaSpace.space2),
                  Text(
                    s.toTargetWeight(toTarget),
                    style: context.elsaText.bodySm.copyWith(
                      color: context.elsaColors.textSecondary,
                    ),
                  ),
                ],
                const ProfileGap(),
                ProfileField(
                  label: s.heightLabelNutrition,
                  value: f.height,
                  keyboardType: TextInputType.number,
                  inputFormatters: ProfileField.integerFormatters,
                  textInputAction: TextInputAction.done,
                  errorText: profileErrorText(s, state.heightError),
                  onChanged: (v) => edit(f.copyWith(height: v)),
                ),
                const ProfileGap(large: true),
                ElsaFieldLabel(s.bodyTypeLabel),
                const SizedBox(height: ElsaSpace.space2),
                ElsaOptionGroup(
                  options: bodyTypeOptions(s),
                  selected: f.bodyType,
                  semanticLabel: s.bodyTypeLabel,
                  onChanged: (v) => edit(f.copyWith(bodyType: v)),
                ),
                const ProfileGap(large: true),
                ElsaFieldLabel(s.dietLabel),
                const SizedBox(height: ElsaSpace.space2),
                Wrap(
                  spacing: ElsaSpace.space2,
                  runSpacing: ElsaSpace.space2,
                  children: [
                    for (final e in dietOptions(s).entries)
                      ElsaChip(
                        label: e.value,
                        selected: f.diet == e.key,
                        onSelected: (_) => edit(f.copyWith(diet: e.key)),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
