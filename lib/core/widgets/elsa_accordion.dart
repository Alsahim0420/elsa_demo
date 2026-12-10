import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';

/// `Acordeón` (Penpot · 02 Onboarding, asistente paso 2 «Cuéntanos de ti»).
///
/// Cabecera de 48: fondo `bg.surface-raised`, radio 10, padding 0 × 12,
/// título 14/700 y CaretDown / CaretUp 16. Abierto, el [child] aparece 12
/// más abajo (se despliega en 250 ms; sin animación si se reduce movimiento).
class ElsaAccordion extends StatelessWidget {
  const ElsaAccordion({
    super.key,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.child,
  });

  final String title;
  final bool expanded;
  final VoidCallback? onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          expanded: expanded,
          child: ElsaPressable(
            onTap: onToggle,
            semanticLabel: title,
            builder: (context, states) {
              final pressed =
                  states.contains(WidgetState.pressed) ||
                  states.contains(WidgetState.hovered);
              return Container(
                height: ElsaSize.controlLg,
                padding: const EdgeInsets.symmetric(
                  horizontal: ElsaSpace.space3,
                ),
                decoration: BoxDecoration(
                  color: pressed ? c.bgSurfaceThird : c.bgSurfaceRaised,
                  borderRadius: ElsaRadius.mdAll,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ExcludeSemantics(
                        child: Text(title, style: t.bodySmBold),
                      ),
                    ),
                    const SizedBox(width: ElsaSpace.space2),
                    Icon(
                      expanded ? ElsaIcons.caretUp : ElsaIcons.caretDown,
                      size: ElsaSize.iconSm,
                      color: c.textPrimary,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        AnimatedSize(
          duration: ElsaMotion.durationOf(context, ElsaMotion.normal),
          curve: ElsaMotion.standard,
          alignment: Alignment.topCenter,
          child: expanded
              ? Padding(
                  padding: const EdgeInsets.only(top: ElsaSpace.space3),
                  child: child,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
