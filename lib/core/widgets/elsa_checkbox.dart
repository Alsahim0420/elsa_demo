import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_pressable.dart';

/// `Componentes / Campo / Checkbox` (apagado, encendido, error).
///
/// Caja 18 × 18, radio 4, texto 12/400 a 12 px. Encendido: fondo verde con
/// «✓» `text.on-brand`. Error: borde `status.danger.fg`. Todo el renglón es
/// pulsable (área táctil ≥ 44 de alto).
class ElsaCheckbox extends StatelessWidget {
  const ElsaCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.hasError = false,
  });

  final bool value;

  /// `null` deshabilita el checkbox.
  final ValueChanged<bool>? onChanged;
  final String label;
  final bool hasError;

  static const double _box = 18;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;

    return ElsaPressable(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      isButton: false,
      toggled: value,
      semanticLabel: label,
      borderRadius: ElsaRadius.xsAll,
      builder: (context, states) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: ElsaSize.touch),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: ElsaMotion.fast,
              width: _box,
              height: _box,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: value ? c.bgBrand : null,
                borderRadius: ElsaRadius.xsAll,
                border: value && !hasError
                    ? null
                    : Border.all(
                        color: hasError ? c.statusDangerFg : c.borderInput,
                        width: ElsaBorderWidth.defaultWidth,
                      ),
              ),
              child: value
                  ? Text(
                      '✓',
                      style: t.label.copyWith(color: c.textOnBrand, height: 1),
                    )
                  : null,
            ),
            const SizedBox(width: ElsaSpace.space3),
            Flexible(
              child: ExcludeSemantics(child: Text(label, style: t.label)),
            ),
          ],
        ),
      ),
    );
  }
}
