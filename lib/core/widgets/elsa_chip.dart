import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_pressable.dart';

/// `Componentes / Chip / Chip` (activo, inactivo).
///
/// Alto 32, padding 8 × 16, radio full, texto 12/600.
/// Activo: fondo `bg.selected`, borde 1 `border.brand`, texto `text.brand`.
/// Inactivo: borde 1,5 `border.chip`, texto `text.secondary`.
class ElsaChip extends StatelessWidget {
  const ElsaChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final duration = ElsaMotion.durationOf(context, ElsaMotion.fast);

    return ElsaPressable(
      onTap: onSelected == null ? null : () => onSelected!(!selected),
      borderRadius: ElsaRadius.fullAll,
      selected: selected,
      semanticLabel: label,
      builder: (context, states) {
        final hovered =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        return AnimatedContainer(
          duration: duration,
          height: ElsaSize.controlSm,
          padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
          decoration: BoxDecoration(
            color: selected
                ? c.bgSelected
                : (hovered ? c.bgSurfaceRaised : null),
            borderRadius: ElsaRadius.fullAll,
            border: Border.all(
              color: selected ? c.borderBrand : c.borderChip,
              width: selected
                  ? ElsaBorderWidth.defaultWidth
                  : ElsaBorderWidth.chip,
            ),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: t.labelSemibold.copyWith(
                color: selected ? c.textBrand : c.textSecondary,
              ),
            ),
          ),
        );
      },
    );
  }
}
