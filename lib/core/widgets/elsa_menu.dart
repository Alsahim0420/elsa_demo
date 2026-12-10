import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_pressable.dart';

/// Opción de [ElsaContextMenu].
class ElsaContextMenuItem<T> {
  const ElsaContextMenuItem({required this.value, required this.label});

  final T value;
  final String label;
}

/// `Menú contextual` (INI-004, menú del avatar) · 200 de ancho, fondo
/// `bg.surface-raised`, radio 10. Filas de 48 con el texto en `body.sm` a
/// 16 del borde.
class ElsaContextMenu<T> extends StatelessWidget {
  const ElsaContextMenu({super.key, required this.items, this.onSelected});

  final List<ElsaContextMenuItem<T>> items;
  final ValueChanged<T>? onSelected;

  static const width = 200.0;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Material(
      color: c.bgSurfaceRaised,
      borderRadius: ElsaRadius.mdAll,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in items)
              ElsaPressable(
                onTap: () => onSelected?.call(item.value),
                semanticLabel: item.label,
                borderRadius: BorderRadius.zero,
                builder: (context, states) => AnimatedContainer(
                  duration: ElsaMotion.instant,
                  height: ElsaSize.controlLg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: ElsaSpace.space4,
                  ),
                  alignment: Alignment.centerLeft,
                  color:
                      states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed)
                      ? c.bgSurfaceThird
                      : null,
                  child: Text(
                    item.label,
                    style: context.elsaText.bodySm.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Abre [ElsaContextMenu] bajo [anchor] (alineado a su borde derecho) y
/// devuelve la opción elegida, o `null` si se cierra tocando fuera. Entra
/// con fundido de 150 ms (100 ms con movimiento reducido).
Future<T?> showElsaContextMenu<T>({
  required BuildContext context,
  required BuildContext anchor,
  required List<ElsaContextMenuItem<T>> items,
}) {
  final box = anchor.findRenderObject()! as RenderBox;
  final overlay =
      Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  final rect = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
  final reduce = ElsaMotion.reduce(context);

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cerrar',
    barrierColor: const Color(0x00000000),
    transitionDuration: reduce ? ElsaMotion.instant : ElsaMotion.fast,
    pageBuilder: (menuContext, _, _) => Stack(
      children: [
        Positioned(
          top: rect.bottom + ElsaSpace.space1,
          right: (overlay.size.width - rect.right).clamp(
            ElsaSpace.space2,
            double.infinity,
          ),
          child: ElsaContextMenu<T>(
            items: items,
            onSelected: (v) => Navigator.of(menuContext).pop(v),
          ),
        ),
      ],
    ),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: ElsaMotion.enter,
        reverseCurve: ElsaMotion.exit,
      ),
      child: child,
    ),
  );
}
