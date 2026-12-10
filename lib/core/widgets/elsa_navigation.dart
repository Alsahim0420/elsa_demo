import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_button.dart';
import 'elsa_icons.dart';
import 'elsa_logo.dart';
import 'elsa_pressable.dart';

// Navegación (sección 05): estructura negra, sin líneas divisorias.
// Barra principal 56 · barra con título 48 · navegación inferior 74 con cinco
// destinos flex 1 · en escritorio, menú lateral de 256.
//
// Los iconos de las barras van en `ElsaIconButton` (área táctil 44). Para que
// el icono de 24 quede a 16 px del borde, como en Penpot, el padding lateral
// de la barra es 16 − (44 − 24) / 2 = 6.
const double _barSidePadding =
    ElsaSpace.space4 - (ElsaSize.touch - ElsaSize.iconLg) / 2;

/// `Componentes / Navegación / AppBar` · 56, fondo `bg.canvas`.
/// Hueco inicial de 24, logo al centro y acción final (campana).
class ElsaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ElsaAppBar({super.key, this.leading, this.trailing, this.center});

  final Widget? leading;
  final Widget? trailing;

  /// Por defecto, el logo.
  final Widget? center;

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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _barSidePadding),
            child: NavigationToolbar(
              leading:
                  leading ?? const SizedBox.square(dimension: ElsaSize.touch),
              middle: center ?? const ElsaLogo(),
              trailing:
                  trailing ?? const SizedBox.square(dimension: ElsaSize.touch),
              middleSpacing: ElsaSpace.space4,
            ),
          ),
        ),
      ),
    );
  }
}

/// `Componentes / Navegación / TitleBar` · 48. Volver (CaretLeft 24),
/// título 16/600 centrado y acción final opcional.
class ElsaTitleBar extends StatelessWidget implements PreferredSizeWidget {
  const ElsaTitleBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  final String title;

  /// Por defecto, `Navigator.maybePop`.
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Size get preferredSize => const Size.fromHeight(ElsaSize.titleBar);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.elsaColors.bgCanvas,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: ElsaSize.titleBar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _barSidePadding),
            child: NavigationToolbar(
              leading: ElsaIconButton(
                icon: ElsaIcons.caretLeft,
                semanticLabel: 'Volver',
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
              middle: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.elsaText.titleMd,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              trailing:
                  trailing ?? const SizedBox.square(dimension: ElsaSize.touch),
              middleSpacing: ElsaSpace.space4,
            ),
          ),
        ),
      ),
    );
  }
}

/// Destino de la navegación inferior o del menú lateral.
class ElsaNavDestination {
  const ElsaNavDestination({required this.label, this.icon, this.iconBuilder})
    : assert(icon != null || iconBuilder != null);

  final String label;
  final IconData? icon;

  /// Para destinos que no son un icono (p. ej. el avatar de «Perfil»).
  final Widget Function(BuildContext context, bool selected)? iconBuilder;
}

/// `Componentes / Navegación / BottomNav` · 74, fondo `bg.canvas`,
/// padding 10 · 8 · 20 · 8. Cinco destinos flex 1: icono 24 + caption 11,
/// separación 8. Activo: `text.brand` y peso 700. Inactivo: icono al 50 %
/// y label `text.secondary`.
class ElsaBottomNav extends StatelessWidget {
  const ElsaBottomNav({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<ElsaNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final duration = ElsaMotion.durationOf(context, ElsaMotion.fast);

    return Material(
      color: c.bgCanvas,
      child: SafeArea(
        top: false,
        child: Container(
          height: ElsaSize.bottomNav,
          // Penpot: padding 10 · 8 · 20 · 8, pero 24 + 8 + 14 = 46 no cabe en
          // 74 − 30. Se fija el alto (74) y el padding superior (10); el aire
          // inferior resulta de 18.
          padding: const EdgeInsets.fromLTRB(
            ElsaSpace.space2,
            ElsaSpace.space2_5,
            ElsaSpace.space2,
            0,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: ElsaPressable(
                    onTap: () => onSelected(i),
                    selected: i == selectedIndex,
                    semanticLabel: destinations[i].label,
                    builder: (context, states) {
                      final selected = i == selectedIndex;
                      final d = destinations[i];
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedOpacity(
                            duration: duration,
                            opacity: selected ? 1 : ElsaOpacity.inactive,
                            child: SizedBox.square(
                              dimension: ElsaSize.iconLg,
                              child:
                                  d.iconBuilder?.call(context, selected) ??
                                  Icon(
                                    d.icon,
                                    size: ElsaSize.iconLg,
                                    color: selected
                                        ? c.textBrand
                                        : c.textPrimary,
                                  ),
                            ),
                          ),
                          const SizedBox(height: ElsaSpace.space2),
                          ExcludeSemantics(
                            child: AnimatedDefaultTextStyle(
                              duration: duration,
                              style: selected
                                  ? t.caption.copyWith(
                                      color: c.textBrand,
                                      fontWeight: ElsaFontWeight.bold,
                                    )
                                  : t.caption.copyWith(color: c.textSecondary),
                              child: Text(
                                d.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `Componentes / Navegación / SideNav` · menú lateral de escritorio.
///
/// Ancho 256, fondo `bg.deep`, padding 24 × 16, separación 8. Logo en una
/// fila de 56 con padding 12; luego 24 de aire. Destinos de 44 (radio 10,
/// padding 12, separación 12): icono 24 + texto 14. Activo: `text.brand` 700.
class ElsaSideNav extends StatelessWidget {
  const ElsaSideNav({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.footer,
  });

  final List<ElsaNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Contenido al pie (`mt-auto`).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;

    return Material(
      color: c.bgDeep,
      child: SizedBox(
        width: ElsaSize.sidebar,
        child: SafeArea(
          right: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ElsaSpace.space4,
              vertical: ElsaSpace.space6,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(
                  height: ElsaSize.appBar,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: ElsaSpace.space3),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ElsaLogo(),
                    ),
                  ),
                ),
                const SizedBox(height: ElsaSpace.space6),
                for (var i = 0; i < destinations.length; i++) ...[
                  if (i > 0) const SizedBox(height: ElsaSpace.space2),
                  ElsaPressable(
                    onTap: () => onSelected(i),
                    selected: i == selectedIndex,
                    semanticLabel: destinations[i].label,
                    builder: (context, states) {
                      final selected = i == selectedIndex;
                      final hover =
                          states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed);
                      final d = destinations[i];
                      final color = selected ? c.textBrand : c.textPrimary;
                      return AnimatedContainer(
                        duration: ElsaMotion.instant,
                        height: ElsaSize.touch,
                        padding: const EdgeInsets.symmetric(
                          horizontal: ElsaSpace.space3,
                        ),
                        decoration: BoxDecoration(
                          color: hover ? c.bgSurfaceRaised : null,
                          borderRadius: ElsaRadius.mdAll,
                        ),
                        child: Row(
                          children: [
                            SizedBox.square(
                              dimension: ElsaSize.iconLg,
                              child:
                                  d.iconBuilder?.call(context, selected) ??
                                  Icon(
                                    d.icon,
                                    size: ElsaSize.iconLg,
                                    color: color,
                                  ),
                            ),
                            const SizedBox(width: ElsaSpace.space3),
                            Expanded(
                              child: ExcludeSemantics(
                                child: Text(
                                  d.label,
                                  style: t.bodySm.copyWith(
                                    color: color,
                                    height: 1.2,
                                    fontWeight: selected
                                        ? ElsaFontWeight.bold
                                        : ElsaFontWeight.regular,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
                const Spacer(),
                ?footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
