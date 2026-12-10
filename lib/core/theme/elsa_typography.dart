// Tipografías de la app (grupo «App» de la biblioteca de Penpot).
// Las tipografías de «Campaña» son para piezas de marketing y no están aquí.
//
// Alto de línea = multiplicador de Penpot. Las marcadas como MAYÚSCULAS en
// Penpot (display.*, title.screen, label.caps) requieren `toUpperCase()` en el
// texto: Flutter no tiene `text-transform`. Los componentes ya lo hacen.

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'elsa_tokens.dart';

@immutable
class ElsaTypography extends ThemeExtension<ElsaTypography> {
  const ElsaTypography({
    required this.displayLg,
    required this.displayMd,
    required this.titleScreen,
    required this.titleScreenDesktop,
    required this.titleSection,
    required this.titleMd,
    required this.titleMdMedium,
    required this.headline,
    required this.metricLg,
    required this.metricLgHighlight,
    required this.bodyLg,
    required this.bodyMd,
    required this.bodySm,
    required this.bodySmMedium,
    required this.bodySmSemibold,
    required this.bodySmBold,
    required this.button,
    required this.label,
    required this.labelMedium,
    required this.labelSemibold,
    required this.labelCaps,
    required this.caption,
    required this.captionBold,
  });

  /// `display.lg` · Archivo 32/900 · MAYÚSCULAS.
  final TextStyle displayLg;

  /// `display.md` · Archivo 24/900 · MAYÚSCULAS.
  final TextStyle displayMd;

  /// `title.screen` (móvil) · Archivo 24/900 · MAYÚSCULAS.
  final TextStyle titleScreen;

  /// `title.screen` (escritorio) · Archivo 30/900 · MAYÚSCULAS.
  final TextStyle titleScreenDesktop;

  /// `title.section` · Archivo 18/700.
  final TextStyle titleSection;

  /// `title.md` · Inter Tight 16/600.
  final TextStyle titleMd;

  /// `title.md.medium` · Inter Tight 16/500.
  final TextStyle titleMdMedium;

  /// `headline` · Inter 20/400.
  final TextStyle headline;

  /// `metric.lg` · Archivo 20/700.
  final TextStyle metricLg;

  /// `metric.lg.highlight` · Archivo 20/800.
  final TextStyle metricLgHighlight;

  /// `body.lg` · Inter 18/400.
  final TextStyle bodyLg;

  /// `body.md` · Inter 16/400.
  final TextStyle bodyMd;

  /// `body.sm` · Inter 14/400.
  final TextStyle bodySm;

  /// `body.sm.medium` · Inter Tight 14/500.
  final TextStyle bodySmMedium;

  /// `body.sm.semibold` · Inter Tight 14/600.
  final TextStyle bodySmSemibold;

  /// `body.sm.bold` · Inter Tight 14/700.
  final TextStyle bodySmBold;

  /// `button` · Inter Tight 15/600.
  final TextStyle button;

  /// `label` · Inter 12/400.
  final TextStyle label;

  /// `label.medium` · Inter Tight 12/500.
  final TextStyle labelMedium;

  /// `label.semibold` · Inter Tight 12/600.
  final TextStyle labelSemibold;

  /// `label.caps` · Inter Tight 11/600 · espaciado 0,88 · MAYÚSCULAS.
  final TextStyle labelCaps;

  /// `caption` · Inter Tight 11/500.
  final TextStyle caption;

  /// `caption.bold` · Inter Tight 11/700.
  final TextStyle captionBold;

  /// Construye las tipografías con [color] (normalmente `color.text.primary`).
  ///
  /// Con [useGoogleFonts] en `false` no se descargan fuentes (útil en tests):
  /// se usa el nombre de la familia y Flutter cae a la fuente del sistema.
  factory ElsaTypography.build({
    required Color color,
    bool useGoogleFonts = true,
  }) {
    TextStyle font(
      String family,
      double size,
      FontWeight weight,
      double height, {
      double letterSpacing = 0,
    }) {
      final base = TextStyle(
        color: color,
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        leadingDistribution: TextLeadingDistribution.even,
      );
      if (!useGoogleFonts) return base.copyWith(fontFamily: family);
      return switch (family) {
        ElsaFontFamily.display => GoogleFonts.archivo(textStyle: base),
        ElsaFontFamily.uiTight => GoogleFonts.interTight(textStyle: base),
        _ => GoogleFonts.inter(textStyle: base),
      };
    }

    const display = ElsaFontFamily.display;
    const ui = ElsaFontFamily.ui;
    const tight = ElsaFontFamily.uiTight;

    return ElsaTypography(
      displayLg: font(
        display,
        ElsaFontSize.size32,
        ElsaFontWeight.black,
        1.188,
      ),
      displayMd: font(
        display,
        ElsaFontSize.size24,
        ElsaFontWeight.black,
        1.167,
      ),
      titleScreen: font(
        display,
        ElsaFontSize.size24,
        ElsaFontWeight.black,
        1.05,
      ),
      titleScreenDesktop: font(
        display,
        ElsaFontSize.size30,
        ElsaFontWeight.black,
        1.05,
      ),
      titleSection: font(
        display,
        ElsaFontSize.size18,
        ElsaFontWeight.bold,
        1.222,
      ),
      titleMd: font(tight, ElsaFontSize.size16, ElsaFontWeight.semibold, 1.25),
      titleMdMedium: font(
        tight,
        ElsaFontSize.size16,
        ElsaFontWeight.medium,
        1.25,
      ),
      headline: font(ui, ElsaFontSize.size20, ElsaFontWeight.regular, 1.2),
      metricLg: font(display, ElsaFontSize.size20, ElsaFontWeight.bold, 1.2),
      metricLgHighlight: font(
        display,
        ElsaFontSize.size20,
        ElsaFontWeight.extrabold,
        1.2,
      ),
      bodyLg: font(ui, ElsaFontSize.size18, ElsaFontWeight.regular, 1.333),
      bodyMd: font(ui, ElsaFontSize.size16, ElsaFontWeight.regular, 1.25),
      bodySm: font(ui, ElsaFontSize.size14, ElsaFontWeight.regular, 1.286),
      bodySmMedium: font(
        tight,
        ElsaFontSize.size14,
        ElsaFontWeight.medium,
        1.286,
      ),
      bodySmSemibold: font(
        tight,
        ElsaFontSize.size14,
        ElsaFontWeight.semibold,
        1.286,
      ),
      bodySmBold: font(tight, ElsaFontSize.size14, ElsaFontWeight.bold, 1.286),
      button: font(tight, ElsaFontSize.size15, ElsaFontWeight.semibold, 1.2),
      label: font(ui, ElsaFontSize.size12, ElsaFontWeight.regular, 1.333),
      labelMedium: font(
        tight,
        ElsaFontSize.size12,
        ElsaFontWeight.medium,
        1.333,
      ),
      labelSemibold: font(
        tight,
        ElsaFontSize.size12,
        ElsaFontWeight.semibold,
        1.333,
      ),
      labelCaps: font(
        tight,
        ElsaFontSize.size11,
        ElsaFontWeight.semibold,
        1.273,
        letterSpacing: 0.88,
      ),
      caption: font(tight, ElsaFontSize.size11, ElsaFontWeight.medium, 1.273),
      captionBold: font(tight, ElsaFontSize.size11, ElsaFontWeight.bold, 1.273),
    );
  }

  List<TextStyle> get _all => [
    displayLg,
    displayMd,
    titleScreen,
    titleScreenDesktop,
    titleSection,
    titleMd,
    titleMdMedium,
    headline,
    metricLg,
    metricLgHighlight,
    bodyLg,
    bodyMd,
    bodySm,
    bodySmMedium,
    bodySmSemibold,
    bodySmBold,
    button,
    label,
    labelMedium,
    labelSemibold,
    labelCaps,
    caption,
    captionBold,
  ];

  static ElsaTypography _fromList(List<TextStyle> s) => ElsaTypography(
    displayLg: s[0],
    displayMd: s[1],
    titleScreen: s[2],
    titleScreenDesktop: s[3],
    titleSection: s[4],
    titleMd: s[5],
    titleMdMedium: s[6],
    headline: s[7],
    metricLg: s[8],
    metricLgHighlight: s[9],
    bodyLg: s[10],
    bodyMd: s[11],
    bodySm: s[12],
    bodySmMedium: s[13],
    bodySmSemibold: s[14],
    bodySmBold: s[15],
    button: s[16],
    label: s[17],
    labelMedium: s[18],
    labelSemibold: s[19],
    labelCaps: s[20],
    caption: s[21],
    captionBold: s[22],
  );

  @override
  ElsaTypography copyWith({
    TextStyle? displayLg,
    TextStyle? displayMd,
    TextStyle? titleScreen,
    TextStyle? titleScreenDesktop,
    TextStyle? titleSection,
    TextStyle? titleMd,
    TextStyle? titleMdMedium,
    TextStyle? headline,
    TextStyle? metricLg,
    TextStyle? metricLgHighlight,
    TextStyle? bodyLg,
    TextStyle? bodyMd,
    TextStyle? bodySm,
    TextStyle? bodySmMedium,
    TextStyle? bodySmSemibold,
    TextStyle? bodySmBold,
    TextStyle? button,
    TextStyle? label,
    TextStyle? labelMedium,
    TextStyle? labelSemibold,
    TextStyle? labelCaps,
    TextStyle? caption,
    TextStyle? captionBold,
  }) {
    return ElsaTypography(
      displayLg: displayLg ?? this.displayLg,
      displayMd: displayMd ?? this.displayMd,
      titleScreen: titleScreen ?? this.titleScreen,
      titleScreenDesktop: titleScreenDesktop ?? this.titleScreenDesktop,
      titleSection: titleSection ?? this.titleSection,
      titleMd: titleMd ?? this.titleMd,
      titleMdMedium: titleMdMedium ?? this.titleMdMedium,
      headline: headline ?? this.headline,
      metricLg: metricLg ?? this.metricLg,
      metricLgHighlight: metricLgHighlight ?? this.metricLgHighlight,
      bodyLg: bodyLg ?? this.bodyLg,
      bodyMd: bodyMd ?? this.bodyMd,
      bodySm: bodySm ?? this.bodySm,
      bodySmMedium: bodySmMedium ?? this.bodySmMedium,
      bodySmSemibold: bodySmSemibold ?? this.bodySmSemibold,
      bodySmBold: bodySmBold ?? this.bodySmBold,
      button: button ?? this.button,
      label: label ?? this.label,
      labelMedium: labelMedium ?? this.labelMedium,
      labelSemibold: labelSemibold ?? this.labelSemibold,
      labelCaps: labelCaps ?? this.labelCaps,
      caption: caption ?? this.caption,
      captionBold: captionBold ?? this.captionBold,
    );
  }

  @override
  ElsaTypography lerp(ElsaTypography? other, double t) {
    if (other == null) return this;
    final a = _all;
    final b = other._all;
    return _fromList([
      for (var i = 0; i < a.length; i++) TextStyle.lerp(a[i], b[i], t)!,
    ]);
  }
}
