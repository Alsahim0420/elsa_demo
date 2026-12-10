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
    this.trailing,
    this.errorText,
  });

  final bool value;

  /// `null` deshabilita el checkbox.
  final ValueChanged<bool>? onChanged;
  final String label;
  final bool hasError;

  /// Contenido a la derecha del texto, fuera del área pulsable (p. ej. los
  /// enlaces a Términos del Servicio · Política de Privacidad).
  final Widget? trailing;

  /// Mensaje bajo la casilla (`label` en `status.danger.fg`). Implica
  /// [hasError].
  final String? errorText;

  static const double _box = 18;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;

    final showError = hasError || errorText != null;
    final box = ElsaPressable(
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
                border: value && !showError
                    ? null
                    : Border.all(
                        color: showError ? c.statusDangerFg : c.borderInput,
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

    if (trailing == null && errorText == null) return box;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            box,
            if (trailing != null) ...[
              const SizedBox(width: ElsaSpace.space2),
              Expanded(child: trailing!),
            ],
          ],
        ),
        if (errorText != null)
          Semantics(
            liveRegion: true,
            child: Text(
              errorText!,
              style: t.label.copyWith(color: c.statusDangerFg),
            ),
          ),
      ],
    );
  }
}
