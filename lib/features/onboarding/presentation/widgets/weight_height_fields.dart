import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// «Peso actual (kg)» y «Estatura (cm)» en fila (separación 12), como en la
/// puerta de datos básicos y en el paso 2 del asistente.
class WeightHeightFields extends StatelessWidget {
  const WeightHeightFields({
    super.key,
    required this.weightController,
    required this.heightController,
    required this.onWeightChanged,
    required this.onHeightChanged,
    this.weightError,
    this.heightError,
  });

  final TextEditingController weightController;
  final TextEditingController heightController;
  final ValueChanged<String> onWeightChanged;
  final ValueChanged<String> onHeightChanged;
  final String? weightError;
  final String? heightError;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ElsaTextField(
            label: s.weightLabel,
            placeholder: s.weightPlaceholder,
            controller: weightController,
            errorText: weightError,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              LengthLimitingTextInputFormatter(5),
            ],
            onChanged: onWeightChanged,
          ),
        ),
        const SizedBox(width: ElsaSpace.space3),
        Expanded(
          child: ElsaTextField(
            label: s.heightLabel,
            placeholder: s.heightPlaceholder,
            controller: heightController,
            errorText: heightError,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            onChanged: onHeightChanged,
          ),
        ),
      ],
    );
  }
}
