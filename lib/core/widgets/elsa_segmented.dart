import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_pressable.dart';

/// `Componentes / Segmented / Segmented`.
///
/// Alto 48, borde 1 `border.default`, radio 10, padding 4, separación 4;
/// opciones flex 1 con radio 8. Activa: fondo `bg.selected`, borde
/// `border.brand` y texto `text.brand` 14/500. El fondo seleccionado se
/// desliza en 150 ms. Se anuncia como grupo con su opción seleccionada.
class ElsaSegmented<T> extends StatelessWidget {
  const ElsaSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.semanticLabel,
  });

  /// Valor → texto visible, en orden.
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T>? onChanged;

  /// Nombre del grupo para lectores de pantalla (p. ej. «Periodo»).
  final String semanticLabel;

  static const double _gap = ElsaSpace.space1;
  static const BorderRadius _optionRadius = BorderRadius.all(
    Radius.circular(8),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final entries = options.entries.toList();
    final index = entries.indexWhere((e) => e.key == selected);
    final duration = ElsaMotion.durationOf(context, ElsaMotion.fast);

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Container(
        height: ElsaSize.controlLg,
        padding: const EdgeInsets.all(ElsaSpace.space1),
        decoration: BoxDecoration(
          borderRadius: ElsaRadius.mdAll,
          border: Border.all(
            color: c.borderDefault,
            width: ElsaBorderWidth.defaultWidth,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final n = entries.length;
            final w = (constraints.maxWidth - _gap * (n - 1)) / n;
            return Stack(
              children: [
                if (index >= 0)
                  AnimatedPositioned(
                    duration: duration,
                    curve: ElsaMotion.standard,
                    left: index * (w + _gap),
                    top: 0,
                    bottom: 0,
                    width: w,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.bgSelected,
                        borderRadius: _optionRadius,
                        border: Border.all(
                          color: c.borderBrand,
                          width: ElsaBorderWidth.defaultWidth,
                        ),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    for (var i = 0; i < n; i++) ...[
                      if (i > 0) const SizedBox(width: _gap),
                      Expanded(
                        child: ElsaPressable(
                          onTap: onChanged == null
                              ? null
                              : () => onChanged!(entries[i].key),
                          selected: i == index,
                          isButton: false,
                          borderRadius: _optionRadius,
                          semanticLabel: entries[i].value,
                          dimWhenDisabled: false,
                          builder: (context, states) => Center(
                            child: AnimatedDefaultTextStyle(
                              duration: duration,
                              style: t.bodySmMedium.copyWith(
                                color: i == index
                                    ? c.textBrand
                                    : c.textSecondary,
                              ),
                              child: ExcludeSemantics(
                                child: Text(entries[i].value),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
