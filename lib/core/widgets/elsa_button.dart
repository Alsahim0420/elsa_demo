import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';
import 'elsa_logo.dart';
import 'elsa_pressable.dart';

/// Variantes de `Componentes / Botón / Botón` (propiedad «Variante»).
enum ElsaButtonVariant {
  /// `primary` · 48. Un solo verde por pantalla.
  primary,

  /// `primary.md` · 40 (en barras).
  primaryMd,

  /// `primary.sm` · 32.
  primarySm,

  /// `secondary` · 40, fondo `bg.surface`.
  secondary,

  /// `outline.brand` · 48, borde y texto verdes.
  outlineBrand,

  /// `outline.neutral` · 48, borde `border.default`.
  outlineNeutral,

  /// `outline.neutral.md` · 40.
  outlineNeutralMd,

  /// `text` · 32, sin fondo.
  text,

  /// `text` verde · 48, sin subrayado («Cancelar» bajo la acción fija de
  /// FEED-014).
  textBrand,
}

/// `Componentes / Botón / Botón`.
///
/// Ancho completo en formularios y modales ([expand]); según contenido en el
/// resto. Hover `#60EB00` · presionado `#47AD00` · deshabilitado 60 % ·
/// cargando con indicador de 20 px. `icon.circle` y `link-arrow` son
/// [ElsaIconCircleButton] y [ElsaLinkArrow].
class ElsaButton extends StatelessWidget {
  const ElsaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ElsaButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.semanticLabel,
  });

  final String label;

  /// `null` deshabilita el botón.
  final VoidCallback? onPressed;
  final ElsaButtonVariant variant;

  /// Icono opcional antes del texto (18, separación 8).
  final IconData? icon;
  final bool loading;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final spec = _ButtonSpec.of(variant, c, t);
    final radius = variant == ElsaButtonVariant.text
        ? ElsaRadius.lgAll
        : ElsaRadius.mdAll;

    return ElsaPressable(
      onTap: loading ? () {} : onPressed,
      borderRadius: radius,
      semanticLabel: semanticLabel ?? label,
      builder: (context, states) {
        final bg = spec.background(states);
        final content = Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: ElsaSize.iconMd, color: spec.foreground),
              const SizedBox(width: ElsaSpace.space2),
            ],
            Flexible(
              child: Text(
                label,
                style: spec.textStyle.copyWith(color: spec.foreground),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );

        return AnimatedContainer(
          duration: ElsaMotion.instant,
          height: spec.height,
          width: expand ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: spec.horizontalPadding),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            border: spec.border == null
                ? null
                : Border.all(
                    color: spec.border!,
                    width: ElsaBorderWidth.defaultWidth,
                  ),
          ),
          child: loading
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    Visibility.maintain(visible: false, child: content),
                    SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: spec.foreground,
                        backgroundColor: const Color(0x00000000),
                        semanticsLabel: 'Cargando',
                      ),
                    ),
                  ],
                )
              : content,
        );
      },
    );
  }
}

class _ButtonSpec {
  const _ButtonSpec({
    required this.height,
    required this.horizontalPadding,
    required this.textStyle,
    required this.foreground,
    required this.background,
    this.border,
  });

  final double height;
  final double horizontalPadding;
  final TextStyle textStyle;
  final Color foreground;
  final Color Function(Set<WidgetState>) background;
  final Color? border;

  static const _transparent = Color(0x00000000);

  static _ButtonSpec of(ElsaButtonVariant v, ElsaColors c, ElsaTypography t) {
    Color brand(Set<WidgetState> s) {
      if (s.contains(WidgetState.pressed)) return c.bgBrandPressed;
      if (s.contains(WidgetState.hovered)) return c.bgBrandHover;
      return c.bgBrand;
    }

    // Hover y presionado: la superficie pasa a `bg.surface-raised`.
    Color Function(Set<WidgetState>) surfaceFrom(Color base) =>
        (s) =>
            s.contains(WidgetState.pressed) || s.contains(WidgetState.hovered)
            ? c.bgSurfaceRaised
            : base;

    return switch (v) {
      ElsaButtonVariant.primary => _ButtonSpec(
        height: ElsaSize.controlLg,
        horizontalPadding: ElsaSpace.space3,
        textStyle: t.button,
        foreground: c.textOnBrand,
        background: brand,
      ),
      ElsaButtonVariant.primaryMd => _ButtonSpec(
        height: ElsaSize.controlMd,
        horizontalPadding: ElsaSpace.space4,
        textStyle: t.bodySmSemibold,
        foreground: c.textOnBrand,
        background: brand,
      ),
      ElsaButtonVariant.primarySm => _ButtonSpec(
        height: ElsaSize.controlSm,
        horizontalPadding: ElsaSpace.space3,
        textStyle: t.button,
        foreground: c.textOnBrand,
        background: brand,
      ),
      ElsaButtonVariant.secondary => _ButtonSpec(
        height: ElsaSize.controlMd,
        horizontalPadding: ElsaSpace.space6,
        textStyle: t.button,
        foreground: c.textPrimary,
        background: surfaceFrom(c.bgSurface),
      ),
      ElsaButtonVariant.outlineBrand => _ButtonSpec(
        height: ElsaSize.controlLg,
        horizontalPadding: ElsaSpace.space6,
        textStyle: t.bodySmMedium,
        foreground: c.textBrand,
        background: surfaceFrom(_transparent),
        border: c.borderBrand,
      ),
      ElsaButtonVariant.outlineNeutral => _ButtonSpec(
        height: ElsaSize.controlLg,
        horizontalPadding: ElsaSpace.space6,
        textStyle: t.bodySmSemibold,
        foreground: c.textPrimary,
        background: surfaceFrom(_transparent),
        border: c.borderDefault,
      ),
      ElsaButtonVariant.outlineNeutralMd => _ButtonSpec(
        height: ElsaSize.controlMd,
        horizontalPadding: ElsaSpace.space4,
        textStyle: t.bodySmSemibold,
        foreground: c.textPrimary,
        background: surfaceFrom(_transparent),
        border: c.borderDefault,
      ),
      ElsaButtonVariant.text => _ButtonSpec(
        height: ElsaSize.controlSm,
        horizontalPadding: ElsaSpace.space4,
        // Penpot: «Botón · text» va subrayado.
        textStyle: t.bodySmMedium.copyWith(
          decoration: TextDecoration.underline,
          decorationColor: c.textPrimary,
        ),
        foreground: c.textPrimary,
        background: surfaceFrom(_transparent),
      ),
      ElsaButtonVariant.textBrand => _ButtonSpec(
        height: ElsaSize.controlLg,
        horizontalPadding: ElsaSpace.space6,
        textStyle: t.bodySmSemibold,
        foreground: c.textBrand,
        background: surfaceFrom(_transparent),
      ),
    };
  }
}

/// Variante `icon.circle` · círculo verde de 32 con icono de 18.
class ElsaIconCircleButton extends StatelessWidget {
  const ElsaIconCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return ElsaPressable(
      onTap: onPressed,
      borderRadius: ElsaRadius.fullAll,
      semanticLabel: semanticLabel,
      builder: (context, states) {
        final bg = states.contains(WidgetState.pressed)
            ? c.bgBrandPressed
            : states.contains(WidgetState.hovered)
            ? c.bgBrandHover
            : c.bgBrand;
        return AnimatedContainer(
          duration: ElsaMotion.instant,
          width: ElsaSize.controlSm,
          height: ElsaSize.controlSm,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, size: ElsaSize.iconMd, color: c.textOnBrand),
        );
      },
    );
  }
}

/// Variante `link-arrow` · texto 12/600 verde + «→», separación 4.
class ElsaLinkArrow extends StatelessWidget {
  const ElsaLinkArrow({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final style = context.elsaText.labelSemibold.copyWith(
      color: context.elsaColors.textBrand,
    );
    return ElsaPressable(
      onTap: onPressed,
      borderRadius: ElsaRadius.xsAll,
      semanticLabel: label,
      builder: (context, states) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label, style: style)),
          const SizedBox(width: ElsaSpace.space1),
          ExcludeSemantics(child: Text('→', style: style)),
        ],
      ),
    );
  }
}

/// `Componentes / Botón / IconButton · plain` · icono de 24 sin fondo.
///
/// El área táctil es de 44 × 44 (`size.touch`, regla de accesibilidad 2);
/// el icono visible mide 24.
class ElsaIconButton extends StatelessWidget {
  const ElsaIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.color,
    this.size = ElsaSize.iconLg,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ElsaPressable(
      onTap: onPressed,
      borderRadius: ElsaRadius.mdAll,
      semanticLabel: semanticLabel,
      builder: (context, states) => SizedBox.square(
        dimension: ElsaSize.touch,
        child: Center(
          child: Icon(
            icon,
            size: size,
            color: color ?? context.elsaColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// `Componentes / Botón / Botón proveedor` (Google, Apple). 48 de alto,
/// ancho completo.
class ElsaProviderButton extends StatelessWidget {
  const ElsaProviderButton({
    super.key,
    required this.provider,
    required this.onPressed,
    this.label,
    this.loading = false,
  });

  final ElsaBrandMark provider;
  final VoidCallback? onPressed;

  /// Por defecto «Continúa con Google» / «Continúa con Apple».
  final String? label;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final isGoogle = provider == ElsaBrandMark.google;
    final text =
        label ?? (isGoogle ? 'Continúa con Google' : 'Continúa con Apple');
    final fg = isGoogle ? c.textOnBrand : c.textPrimary;
    final style = (isGoogle ? t.button : t.bodySmSemibold).copyWith(color: fg);

    return ElsaPressable(
      onTap: loading ? () {} : onPressed,
      semanticLabel: text,
      builder: (context, states) {
        final pressed = states.contains(WidgetState.pressed);
        final hovered = states.contains(WidgetState.hovered);
        final bg = isGoogle
            ? (pressed
                  ? c.bgBrandPressed
                  : hovered
                  ? c.bgBrandHover
                  : c.bgBrand)
            : (pressed || hovered
                  ? c.bgSurfaceRaised
                  : const Color(0x00000000));
        return AnimatedContainer(
          duration: ElsaMotion.instant,
          height: ElsaSize.controlLg,
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isGoogle ? ElsaSpace.space3 : ElsaSpace.space6,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: ElsaRadius.mdAll,
            border: isGoogle
                ? null
                : Border.all(
                    color: c.borderDefault,
                    width: ElsaBorderWidth.defaultWidth,
                  ),
          ),
          child: loading
              ? Center(
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElsaBrandLogo(provider),
                    const SizedBox(width: ElsaSpace.space2),
                    Flexible(
                      child: Text(
                        text,
                        style: style,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

/// `Componentes / Navegación / Botón de tema` · 40 × 40, borde
/// `border.default`, radio 10. Muestra el sol en oscuro (pasa a claro) y la
/// luna en claro (pasa a oscuro).
class ElsaThemeToggle extends StatelessWidget {
  const ElsaThemeToggle({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ElsaPressable(
      onTap: onPressed,
      semanticLabel: isDark ? 'Cambiar a tema claro' : 'Cambiar a tema oscuro',
      builder: (context, states) => AnimatedContainer(
        duration: ElsaMotion.instant,
        width: ElsaSize.controlMd,
        height: ElsaSize.controlMd,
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
        child: Icon(
          isDark ? ElsaIcons.sun : ElsaIcons.moon,
          size: ElsaSize.iconMd,
          color: c.textPrimary,
        ),
      ),
    );
  }
}
