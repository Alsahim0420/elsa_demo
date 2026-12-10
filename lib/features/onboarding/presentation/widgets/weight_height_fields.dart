import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/validators/onboarding_validators.dart';

/// «Peso actual (kg)» y «Estatura (cm)» con reglas deslizables, uno debajo
/// del otro, como en la puerta de datos básicos y en el paso 2 del
/// asistente. El peso va de medio en medio kilo; la estatura, de centímetro
/// en centímetro. Los valores se entregan como texto (con coma decimal),
/// igual que antes con los campos, para no cambiar los validadores.
class WeightHeightFields extends StatelessWidget {
  const WeightHeightFields({
    super.key,
    required this.weight,
    required this.height,
    required this.onWeightChanged,
    required this.onHeightChanged,
    this.weightError,
    this.heightError,
  });

  /// Texto actual («68», «68,5»); vacío si aún no se eligió.
  final String weight;
  final String height;
  final ValueChanged<String> onWeightChanged;
  final ValueChanged<String> onHeightChanged;
  final String? weightError;
  final String? heightError;

  static String _weightText(double kg) => kg == kg.roundToDouble()
      ? kg.toStringAsFixed(0)
      : kg.toStringAsFixed(1).replaceAll('.', ',');

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final weightKg = OnboardingValidators.parseWeight(weight);
    final heightCm = OnboardingValidators.parseHeight(height);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaRulerPicker(
          key: const ValueKey('weight'),
          label: s.weightLabel,
          unit: s.unitKg,
          value: weightKg,
          min: OnboardingValidators.minWeightKg,
          max: OnboardingValidators.maxWeightKg,
          initialValue: OnboardingValidators.defaultWeightKg,
          step: 0.5,
          decimals: weightKg != null && weightKg != weightKg.roundToDouble()
              ? 1
              : 0,
          hint: s.rulerHint,
          errorText: weightError,
          decreaseLabel: s.pickerDecrease,
          increaseLabel: s.pickerIncrease,
          onChanged: (v) => onWeightChanged(_weightText(v)),
        ),
        const SizedBox(height: ElsaSpace.space4),
        ElsaRulerPicker(
          key: const ValueKey('height'),
          label: s.heightLabel,
          unit: s.unitCm,
          value: heightCm?.toDouble(),
          min: OnboardingValidators.minHeightCm.toDouble(),
          max: OnboardingValidators.maxHeightCm.toDouble(),
          initialValue: OnboardingValidators.defaultHeightCm.toDouble(),
          hint: s.rulerHint,
          errorText: heightError,
          decreaseLabel: s.pickerDecrease,
          increaseLabel: s.pickerIncrease,
          onChanged: (v) => onHeightChanged(v.round().toString()),
        ),
      ],
    );
  }
}
