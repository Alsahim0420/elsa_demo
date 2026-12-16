import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';
import 'elsa_logo.dart';
import 'elsa_pressable.dart';

// Lado derecho de la barra: el último icono (24, área táctil 44) queda a
// 16 px del borde, como en Penpot.
const double _trailingPadding =
    ElsaSpace.space4 - (ElsaSize.touch - ElsaSize.iconLg) / 2;

/// `Barra superior de la app (SD 11.7) · compuesta` (móvil) · 56, fondo
/// `bg.canvas`: logo a 16 del borde y las acciones a la derecha (chip del
/// plan, tema, campana, calendario y avatar).
///
/// Las acciones van en fila al final; si una debe encogerse en pantallas
/// angostas (el chip del plan), envuélvela en [Flexible].
class ElsaAppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const ElsaAppTopBar({super.key, this.actions = const []});

  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(ElsaSize.appBar);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.elsaColors.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: ElsaSize.appBar,
          child: Row(
            children: [
              const SizedBox(width: ElsaSpace.space4),
              const ElsaLogo(),
              const SizedBox(width: ElsaSpace.space4),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions,
                ),
              ),
              const SizedBox(width: _trailingPadding),
            ],
          ),
        ),
      ),
    );
  }
}

/// `Chip del plan` de la barra superior (SD 11.7) · 40 de alto, borde
/// `border.default`, radio 10, padding 8, texto `label.semibold`
/// («5 días Premium», «PREMIUM», «Renueva en 5 días», «Quiero ser
/// Premium»). Se recorta con «…» si no cabe.
class ElsaPlanChip extends StatelessWidget {
  const ElsaPlanChip({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return ElsaPressable(
      onTap: onPressed,
      semanticLabel: label,
      dimWhenDisabled: false,
      builder: (context, states) => AnimatedContainer(
        duration: ElsaMotion.instant,
        height: ElsaSize.controlMd,
        padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color:
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed)
              ? c.bgSurfaceRaised
              : null,
          borderRadius: ElsaRadius.mdAll,
          border: Border.all(
            color: c.borderDefault,
            width: ElsaBorderWidth.defaultWidth,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.elsaText.labelSemibold.copyWith(color: c.textPrimary),
        ),
      ),
    );
  }
}

/// `Campana` de la barra superior (SD 11.7): icono Bell de 24 con el
/// `Contador` (16 × 14, radio 9, `bg.surface-raised`, `caption.bold`)
/// arriba a la derecha. Sin pendientes no hay contador; más de 9 → «9+».
/// Área táctil de 44.
class ElsaNotificationBell extends StatelessWidget {
  const ElsaNotificationBell({
    super.key,
    required this.count,
    required this.semanticLabel,
    this.onPressed,
  });

  /// Notificaciones sin leer.
  final int count;
  final String semanticLabel;
  final VoidCallback? onPressed;

  /// Texto del contador; `null` si no hay pendientes.
  static String? counterLabel(int count) =>
      count <= 0 ? null : (count > 9 ? '9+' : '$count');

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final counter = counterLabel(count);
    return ElsaPressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      dimWhenDisabled: false,
      builder: (context, _) => SizedBox.square(
        dimension: ElsaSize.touch,
        child: Center(
          child: SizedBox.square(
            dimension: ElsaSize.iconLg,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  ElsaIcons.bell,
                  size: ElsaSize.iconLg,
                  color: c.textPrimary,
                ),
                Positioned(
                  top: -ElsaSpace.space1_5,
                  left: ElsaSpace.space3,
                  // Propuesto: el contador entra y cambia con una escala
                  // corta (sin animación si se reduce el movimiento).
                  child: AnimatedSwitcher(
                    duration: ElsaMotion.durationOf(context, ElsaMotion.fast),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: counter == null
                        ? const SizedBox.shrink()
                        : Container(
                            key: ValueKey(counter),
                            constraints: const BoxConstraints(
                              minWidth: ElsaSpace.space4,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: ElsaSpace.space1,
                            ),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.bgSurfaceRaised,
                              borderRadius: ElsaRadius.fullAll,
                            ),
                            child: Text(
                              counter,
                              style: context.elsaText.captionBold.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
