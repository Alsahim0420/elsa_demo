import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_pressable.dart';

/// `Campo · opciones` (Penpot · SD 12.1, p. ej. «Nivel deportivo»).
///
/// Opciones en fila (flex 1, separación 8) de 48 de alto, radio 10, texto
/// 14/400 centrado. Sin seleccionar: fondo `bg.surface-raised`.
/// Seleccionada: fondo `bg.selected`, borde 1 `border.brand` y texto
/// `text.brand`. Puede no haber ninguna seleccionada.
class ElsaOptionGroup<T> extends StatelessWidget {
  const ElsaOptionGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.semanticLabel,
  });

  /// Valor → texto visible, en orden.
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T>? onChanged;

  /// Nombre del grupo para lectores de pantalla.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final duration = ElsaMotion.durationOf(context, ElsaMotion.fast);
    final entries = options.entries.toList();

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Row(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) const SizedBox(width: ElsaSpace.space2),
            Expanded(
              child: ElsaPressable(
                onTap: onChanged == null
                    ? null
                    : () => onChanged!(entries[i].key),
                selected: entries[i].key == selected,
                semanticLabel: entries[i].value,
                builder: (context, states) {
                  final isSelected = entries[i].key == selected;
                  final hover =
                      states.contains(WidgetState.pressed) ||
                      states.contains(WidgetState.hovered);
                  return AnimatedContainer(
                    duration: duration,
                    height: ElsaSize.controlLg,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: ElsaSpace.space1,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? c.bgSelected
                          : (hover ? c.bgSurfaceThird : c.bgSurfaceRaised),
                      borderRadius: ElsaRadius.mdAll,
                      border: Border.all(
                        color: isSelected
                            ? c.borderBrand
                            : const Color(0x00000000),
                        width: ElsaBorderWidth.defaultWidth,
                      ),
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        entries[i].value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySm.copyWith(
                          color: isSelected ? c.textBrand : c.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
