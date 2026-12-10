// ThemeData de ELSA 360, según la sección 07 «Implementación web y móvil» de
// Penpot: ColorScheme, elevación 0, botones de 48 con radio 10, inputs con
// borde border.input, NavigationBar de 74 y diálogos con velo al 70 %.

import 'package:material_ui/material_ui.dart';

import 'elsa_colors.dart';
import 'elsa_tokens.dart';
import 'elsa_typography.dart';

abstract final class ElsaTheme {
  /// Tema oscuro (por defecto). La app no sigue el tema del sistema.
  static ThemeData dark({bool useGoogleFonts = true}) =>
      _build(ElsaColors.dark, Brightness.dark, useGoogleFonts);

  /// Tema claro: solo si la persona lo elige con el botón de tema.
  static ThemeData light({bool useGoogleFonts = true}) =>
      _build(ElsaColors.light, Brightness.light, useGoogleFonts);

  static ThemeData _build(ElsaColors c, Brightness brightness, bool gf) {
    final t = ElsaTypography.build(color: c.textPrimary, useGoogleFonts: gf);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.bgBrand,
      onPrimary: c.textOnBrand,
      primaryContainer: c.bgSelected,
      onPrimaryContainer: c.textBrand,
      secondary: c.bgBrand,
      onSecondary: c.textOnBrand,
      secondaryContainer: c.bgSelected,
      onSecondaryContainer: c.textBrand,
      tertiary: c.statusInfoFg,
      onTertiary: c.bgCanvas,
      error: c.statusDangerFg,
      onError: c.bgCanvas,
      errorContainer: c.statusDangerBg,
      onErrorContainer: c.statusDangerFg,
      surface: c.bgSurface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.bgCanvas,
      surfaceContainerLow: c.bgSurface,
      surfaceContainer: c.bgSurface,
      surfaceContainerHigh: c.bgSurfaceRaised,
      surfaceContainerHighest: c.bgSurfaceThird,
      outline: c.borderInput,
      outlineVariant: c.borderDefault,
      shadow: const Color(0x00000000),
      scrim: c.bgOverlay,
      surfaceTint: const Color(0x00000000),
      inverseSurface: c.textPrimary,
      onInverseSurface: c.bgCanvas,
      inversePrimary: c.textBrand,
    );

    final textTheme = TextTheme(
      displayLarge: t.displayLg,
      displayMedium: t.displayMd,
      displaySmall: t.titleScreen,
      headlineLarge: t.titleScreen,
      headlineMedium: t.headline,
      headlineSmall: t.metricLg,
      titleLarge: t.titleSection,
      titleMedium: t.titleMd,
      titleSmall: t.bodySmSemibold,
      bodyLarge: t.bodyMd,
      bodyMedium: t.bodySm,
      bodySmall: t.label,
      labelLarge: t.button,
      labelMedium: t.labelMedium,
      labelSmall: t.caption,
    );

    final buttonShape = WidgetStatePropertyAll<OutlinedBorder>(
      RoundedRectangleBorder(borderRadius: ElsaRadius.mdAll),
    );
    const buttonMinSize = WidgetStatePropertyAll(Size(64, ElsaSize.controlLg));
    const noElevation = WidgetStatePropertyAll<double>(0);
    final transparent = const Color(0x00000000);

    OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
      borderRadius: ElsaRadius.mdAll,
      borderSide: BorderSide(color: color, width: ElsaBorderWidth.defaultWidth),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bgCanvas,
      canvasColor: c.bgCanvas,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      fontFamily: ElsaFontFamily.ui,
      extensions: [c, t],
      splashFactory: NoSplash.splashFactory,
      highlightColor: transparent,
      hoverColor: c.bgSurfaceRaised,
      focusColor: transparent,
      dividerColor: c.borderDefault,
      disabledColor: c.textSecondary,
      iconTheme: IconThemeData(color: c.textPrimary, size: ElsaSize.iconLg),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ElsaPageTransitionsBuilder(),
          TargetPlatform.iOS: ElsaPageTransitionsBuilder(),
          TargetPlatform.macOS: ElsaPageTransitionsBuilder(),
          TargetPlatform.windows: ElsaPageTransitionsBuilder(),
          TargetPlatform.linux: ElsaPageTransitionsBuilder(),
          TargetPlatform.fuchsia: ElsaPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.bgCanvas,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: transparent,
        centerTitle: true,
        toolbarHeight: ElsaSize.appBar,
        titleTextStyle: t.titleMd,
        iconTheme: IconThemeData(color: c.textPrimary, size: ElsaSize.iconLg),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: buttonMinSize,
          shape: buttonShape,
          elevation: noElevation,
          textStyle: WidgetStatePropertyAll(t.button),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: ElsaSpace.space3),
          ),
          foregroundColor: WidgetStatePropertyAll(c.textOnBrand),
          backgroundColor: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) {
              return c.bgBrand.withValues(alpha: ElsaOpacity.disabled);
            }
            if (s.contains(WidgetState.pressed)) return c.bgBrandPressed;
            if (s.contains(WidgetState.hovered)) return c.bgBrandHover;
            return c.bgBrand;
          }),
          overlayColor: WidgetStatePropertyAll(transparent),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: buttonMinSize,
          shape: buttonShape,
          elevation: noElevation,
          textStyle: WidgetStatePropertyAll(t.bodySmSemibold),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: ElsaSpace.space6),
          ),
          foregroundColor: WidgetStatePropertyAll(c.textPrimary),
          side: WidgetStatePropertyAll(
            BorderSide(
              color: c.borderDefault,
              width: ElsaBorderWidth.defaultWidth,
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.pressed) ||
                    s.contains(WidgetState.hovered)
                ? c.bgSurfaceRaised
                : transparent,
          ),
          overlayColor: WidgetStatePropertyAll(transparent),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(48, ElsaSize.controlSm),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: ElsaRadius.lgAll),
          ),
          textStyle: WidgetStatePropertyAll(t.bodySmMedium),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
          ),
          foregroundColor: WidgetStatePropertyAll(c.textPrimary),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.pressed) ||
                    s.contains(WidgetState.hovered)
                ? c.bgSurfaceRaised
                : transparent,
          ),
          overlayColor: WidgetStatePropertyAll(transparent),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size.square(ElsaSize.touch),
          ),
          iconSize: const WidgetStatePropertyAll(ElsaSize.iconLg),
          foregroundColor: WidgetStatePropertyAll(c.textPrimary),
          overlayColor: WidgetStatePropertyAll(transparent),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: ElsaSpace.space3,
          vertical: ElsaSpace.space2_5,
        ),
        hintStyle: t.bodySm.copyWith(color: c.textSecondary),
        labelStyle: t.labelCaps,
        errorStyle: t.label.copyWith(color: c.statusDangerFg),
        border: inputBorder(c.borderInput),
        enabledBorder: inputBorder(c.borderInput),
        focusedBorder: inputBorder(c.focus),
        errorBorder: inputBorder(c.statusDangerFg),
        focusedErrorBorder: inputBorder(c.statusDangerFg),
        disabledBorder: inputBorder(
          c.borderInput.withValues(alpha: ElsaOpacity.disabled),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.focus,
        selectionColor: c.bgSelected,
        selectionHandleColor: c.focus,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: ElsaSize.bottomNav,
        backgroundColor: c.bgCanvas,
        surfaceTintColor: transparent,
        elevation: 0,
        indicatorColor: transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? t.caption.copyWith(
                  color: c.textBrand,
                  fontWeight: ElsaFontWeight.bold,
                )
              : t.caption.copyWith(color: c.textSecondary),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? IconThemeData(color: c.textBrand, size: ElsaSize.iconLg)
              : IconThemeData(
                  color: c.textPrimary.withValues(alpha: ElsaOpacity.inactive),
                  size: ElsaSize.iconLg,
                ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.bgDeep,
        elevation: 0,
        indicatorColor: transparent,
        selectedIconTheme: IconThemeData(
          color: c.textBrand,
          size: ElsaSize.iconLg,
        ),
        unselectedIconTheme: IconThemeData(
          color: c.textPrimary,
          size: ElsaSize.iconLg,
        ),
        selectedLabelTextStyle: t.bodySm.copyWith(
          color: c.textBrand,
          fontWeight: ElsaFontWeight.bold,
        ),
        unselectedLabelTextStyle: t.bodySm,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.bgSurface,
        surfaceTintColor: transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: ElsaRadius.mdAll),
        insetPadding: const EdgeInsets.all(ElsaSpace.space2),
        barrierColor: c.bgOverlay,
        titleTextStyle: t.titleMd,
        contentTextStyle: t.bodySm,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.bgSurface,
        surfaceTintColor: transparent,
        elevation: 0,
        modalElevation: 0,
        modalBarrierColor: c.bgOverlay,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(ElsaRadius.md),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: c.bgSurface,
        surfaceTintColor: transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: ElsaRadius.mdAll),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: transparent,
        selectedColor: c.bgSelected,
        labelStyle: t.labelSemibold.copyWith(color: c.textSecondary),
        secondaryLabelStyle: t.labelSemibold.copyWith(color: c.textBrand),
        padding: const EdgeInsets.symmetric(
          horizontal: ElsaSpace.space4,
          vertical: ElsaSpace.space2,
        ),
        shape: const StadiumBorder(),
        side: BorderSide(color: c.borderChip, width: ElsaBorderWidth.chip),
        showCheckmark: false,
        elevation: 0,
        pressElevation: 0,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: ElsaRadius.xsAll),
        side: BorderSide(
          color: c.borderInput,
          width: ElsaBorderWidth.defaultWidth,
        ),
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.bgBrand : transparent,
        ),
        checkColor: WidgetStatePropertyAll(c.textOnBrand),
        overlayColor: WidgetStatePropertyAll(transparent),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.bgCanvas : c.textPrimary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? c.bgBrand : c.bgSurfaceRaised,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? c.borderBrand : c.borderInput,
        ),
        trackOutlineWidth: const WidgetStatePropertyAll(
          ElsaBorderWidth.defaultWidth,
        ),
        overlayColor: WidgetStatePropertyAll(transparent),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.bgBrand,
        linearTrackColor: c.bgSurfaceThird,
        circularTrackColor: c.bgSurfaceThird,
        linearMinHeight: 6,
      ),
      dividerTheme: DividerThemeData(
        color: c.borderDefault,
        thickness: ElsaBorderWidth.defaultWidth,
        space: ElsaBorderWidth.defaultWidth,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.bgSurfaceRaised,
        contentTextStyle: t.bodySmMedium,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: ElsaRadius.mdAll),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.bgSurfaceRaised,
          borderRadius: ElsaRadius.mdAll,
        ),
        textStyle: t.label,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(c.scrollbarThumb),
      ),
      listTileTheme: ListTileThemeData(
        tileColor: c.bgSurface,
        textColor: c.textPrimary,
        iconColor: c.textPrimary,
        titleTextStyle: t.bodySmMedium,
        subtitleTextStyle: t.bodySm.copyWith(color: c.textSecondary),
      ),
    );
  }
}

/// Acceso corto a los tokens del tema desde cualquier widget.
extension ElsaThemeContext on BuildContext {
  ElsaColors get elsaColors => Theme.of(this).extension<ElsaColors>()!;
  ElsaTypography get elsaText => Theme.of(this).extension<ElsaTypography>()!;
}

/// Navegación entre pantallas (móvil): deslizamiento horizontal + fundido,
/// 350 ms, curva standard. Con movimiento reducido: solo fundido de 100 ms.
class ElsaPageTransitionsBuilder extends PageTransitionsBuilder {
  const ElsaPageTransitionsBuilder();

  @override
  Duration get transitionDuration => ElsaMotion.slow;

  @override
  Duration get reverseTransitionDuration => ElsaMotion.slow;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (ElsaMotion.reduce(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    final curved = CurvedAnimation(
      parent: animation,
      curve: ElsaMotion.standard,
      reverseCurve: ElsaMotion.exit,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0.08, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
