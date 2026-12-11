// GENERADO a partir de los tokens de Penpot (Elsa360 · Sistema de diseño).
// Sets: ELSA/Semantic/Dark y ELSA/Semantic/Light. No editar a mano: si cambia
// un token en Penpot, se actualiza aquí con el mismo nombre.

import 'package:material_ui/material_ui.dart';

/// Estados semánticos (`color.status.*`).
enum ElsaStatus { success, warning, danger, info }

/// Colores semánticos de ELSA, por tema. Cada campo es un token de Penpot:
/// `color.bg.surface-raised` → [bgSurfaceRaised].
@immutable
class ElsaColors extends ThemeExtension<ElsaColors> {
  const ElsaColors({
    required this.bgCanvas,
    required this.bgDeep,
    required this.bgSurface,
    required this.bgSurfaceRaised,
    required this.bgSurfaceThird,
    required this.bgSurfaceInset,
    required this.bgOverlay,
    required this.bgSelected,
    required this.bgBrand,
    required this.bgBrandHover,
    required this.bgBrandPressed,
    required this.bgBubbleUser,
    required this.bgBubbleCoach,
    required this.textPrimary,
    required this.textSecondary,
    required this.textOnBrand,
    required this.textBrand,
    required this.borderDefault,
    required this.borderInput,
    required this.borderBrand,
    required this.borderChip,
    required this.stepperLine,
    required this.focus,
    required this.logo,
    required this.scrollbarThumb,
    required this.statusSuccessFg,
    required this.statusSuccessBg,
    required this.statusWarningFg,
    required this.statusWarningBg,
    required this.statusWarningValue,
    required this.statusDangerFg,
    required this.statusDangerBg,
    required this.statusInfoFg,
    required this.statusInfoBg,
    required this.dataPrimary,
    required this.dataHeartRate,
    required this.dataPower,
    required this.dataZone1,
    required this.dataZone2,
    required this.dataZone3,
    required this.dataZone4,
    required this.dataZone5,
    required this.dataZone6,
    required this.dataAxis,
    required this.dataGrid,
    required this.dataBg,
    required this.dataTrack,
    required this.dataReference,
    required this.dataDrop,
  });

  /// `color.bg.canvas`
  final Color bgCanvas;

  /// `color.bg.deep`
  final Color bgDeep;

  /// `color.bg.surface`
  final Color bgSurface;

  /// `color.bg.surface-raised`
  final Color bgSurfaceRaised;

  /// `color.bg.surface-third`
  final Color bgSurfaceThird;

  /// `color.bg.surface-inset`
  final Color bgSurfaceInset;

  /// `color.bg.overlay`
  final Color bgOverlay;

  /// `color.bg.selected`
  final Color bgSelected;

  /// `color.bg.brand`
  final Color bgBrand;

  /// `color.bg.brand-hover`
  final Color bgBrandHover;

  /// `color.bg.brand-pressed`
  final Color bgBrandPressed;

  /// `color.bg.bubble-user`
  final Color bgBubbleUser;

  /// `color.bg.bubble-coach`
  final Color bgBubbleCoach;

  /// `color.text.primary`
  final Color textPrimary;

  /// `color.text.secondary`
  final Color textSecondary;

  /// `color.text.on-brand`
  final Color textOnBrand;

  /// `color.text.brand`
  final Color textBrand;

  /// `color.border.default`
  final Color borderDefault;

  /// `color.border.input`
  final Color borderInput;

  /// `color.border.brand`
  final Color borderBrand;

  /// `color.border.chip`
  final Color borderChip;

  /// `color.stepper.line`
  final Color stepperLine;

  /// `color.focus`
  final Color focus;

  /// `color.logo`
  final Color logo;

  /// `color.scrollbar.thumb`
  final Color scrollbarThumb;

  /// `color.status.success.fg`
  final Color statusSuccessFg;

  /// `color.status.success.bg`
  final Color statusSuccessBg;

  /// `color.status.warning.fg`
  final Color statusWarningFg;

  /// `color.status.warning.bg`
  final Color statusWarningBg;

  /// `color.status.warning-value`
  final Color statusWarningValue;

  /// `color.status.danger.fg`
  final Color statusDangerFg;

  /// `color.status.danger.bg`
  final Color statusDangerBg;

  /// `color.status.info.fg`
  final Color statusInfoFg;

  /// `color.status.info.bg`
  final Color statusInfoBg;

  /// `color.data.primary`
  final Color dataPrimary;

  /// `color.data.heart-rate`
  final Color dataHeartRate;

  /// `color.data.power`
  final Color dataPower;

  /// `color.data.zone.1`
  final Color dataZone1;

  /// `color.data.zone.2`
  final Color dataZone2;

  /// `color.data.zone.3`
  final Color dataZone3;

  /// `color.data.zone.4`
  final Color dataZone4;

  /// `color.data.zone.5`
  final Color dataZone5;

  /// Zona 6 de potencia (capacidad anaeróbica). Propuesto: Penpot solo
  /// define cinco colores de zona; es un tono más intenso de la zona 5.
  final Color dataZone6;

  /// `color.data.axis`
  final Color dataAxis;

  /// `color.data.grid`
  final Color dataGrid;

  /// `color.data.bg`
  final Color dataBg;

  /// `color.data.track`
  final Color dataTrack;

  /// `color.data.reference`
  final Color dataReference;

  /// `color.data.drop`
  final Color dataDrop;

  /// Tema oscuro (por defecto).
  static const dark = ElsaColors(
    bgCanvas: Color(0xFF030700),
    bgDeep: Color(0xFF030700),
    bgSurface: Color(0xFF14180F),
    bgSurfaceRaised: Color(0xFF1F2418),
    bgSurfaceThird: Color(0xFF2A3122),
    bgSurfaceInset: Color(0xFF030700),
    bgOverlay: Color(0xB3030700),
    bgSelected: Color(0xFF2C3B1E),
    bgBrand: Color(0xFF54CF00),
    bgBrandHover: Color(0xFF60EB00),
    bgBrandPressed: Color(0xFF47AD00),
    bgBubbleUser: Color(0xFF1F2418),
    bgBubbleCoach: Color(0xFF14180F),
    textPrimary: Color(0xFFF0F2ED),
    textSecondary: Color(0xFF9AA293),
    textOnBrand: Color(0xFF030700),
    textBrand: Color(0xFF54CF00),
    borderDefault: Color(0xFF292D25),
    borderInput: Color(0xFF696D66),
    borderBrand: Color(0xFF54CF00),
    borderChip: Color(0xFF9AA293),
    stepperLine: Color(0xFF2A3122),
    focus: Color(0xFF54CF00),
    logo: Color(0xFF54CF00),
    scrollbarThumb: Color(0xFF696D66),
    statusSuccessFg: Color(0xFF54CF00),
    statusSuccessBg: Color(0xFF2C3B1E),
    statusWarningFg: Color(0xFFFFAB00),
    statusWarningBg: Color(0xFF4C3F36),
    statusWarningValue: Color(0xFFFFBA00),
    statusDangerFg: Color(0xFFF87171),
    statusDangerBg: Color(0xFF492727),
    statusInfoFg: Color(0xFF409EFF),
    statusInfoBg: Color(0xFF23303F),
    dataPrimary: Color(0xFF54CF00),
    dataHeartRate: Color(0xFFFF4500),
    dataPower: Color(0xFFFFD700),
    dataZone1: Color(0xFF5DADE2),
    dataZone2: Color(0xFF48C9B0),
    dataZone3: Color(0xFFF9E79F),
    dataZone4: Color(0xFFEB984E),
    dataZone5: Color(0xFFEC7063),
    dataZone6: Color(0xFFC0392B), // propuesto
    dataAxis: Color(0xFF9AA293),
    dataGrid: Color(0xFF292D25),
    dataBg: Color(0xFF030700),
    dataTrack: Color(0xFF2A3122),
    dataReference: Color(0xFF9AA293),
    dataDrop: Color(0xFFFFAB00),
  );

  /// Tema claro (solo si la persona lo elige).
  static const light = ElsaColors(
    bgCanvas: Color(0xFFFFFFFF),
    bgDeep: Color(0xFFFFFFFF),
    bgSurface: Color(0xFFF4F6F2),
    bgSurfaceRaised: Color(0xFFE9ECE7),
    bgSurfaceThird: Color(0xFFDCDFD9),
    bgSurfaceInset: Color(0xFFFFFFFF),
    bgOverlay: Color(0xB3030700),
    bgSelected: Color(0xFFD9F4C7),
    bgBrand: Color(0xFF54CF00),
    bgBrandHover: Color(0xFF60EB00),
    bgBrandPressed: Color(0xFF47AD00),
    bgBubbleUser: Color(0xFFE9ECE7),
    bgBubbleCoach: Color(0xFFF4F6F2),
    textPrimary: Color(0xFF1F2418),
    textSecondary: Color(0xFF5F645B),
    textOnBrand: Color(0xFF030700),
    textBrand: Color(0xFF266702),
    borderDefault: Color(0xFFDCDFD9),
    borderInput: Color(0xFF848880),
    borderBrand: Color(0xFF266702),
    borderChip: Color(0xFF848880),
    stepperLine: Color(0xFFDCDFD9),
    focus: Color(0xFF266702),
    logo: Color(0xFF030700),
    scrollbarThumb: Color(0xFF696D66),
    statusSuccessFg: Color(0xFF266702),
    statusSuccessBg: Color(0xFFD9F4C7),
    statusWarningFg: Color(0xFF795A0E),
    statusWarningBg: Color(0xFFFFEDC7),
    statusWarningValue: Color(0xFF795A0E),
    statusDangerFg: Color(0xFF76433C),
    statusDangerBg: Color(0xFFFDE0E0),
    statusInfoFg: Color(0xFF2C5574),
    statusInfoBg: Color(0xFFD5EAFF),
    dataPrimary: Color(0xFF3F9F00),
    dataHeartRate: Color(0xFFFF4500),
    dataPower: Color(0xFFA48903),
    dataZone1: Color(0xFF4192C6),
    dataZone2: Color(0xFF069D87),
    dataZone3: Color(0xFF9C8B45),
    dataZone4: Color(0xFFC87729),
    dataZone5: Color(0xFFE06559),
    dataZone6: Color(0xFFB03A2E), // propuesto
    dataAxis: Color(0xFF5F645B),
    dataGrid: Color(0xFFDCDFD9),
    dataBg: Color(0xFFF4F6F2),
    dataTrack: Color(0xFFDCDFD9),
    dataReference: Color(0xFF5F645B),
    dataDrop: Color(0xFF795A0E),
  );

  /// Color de texto/icono de un estado (`color.status.<estado>.fg`).
  Color statusFg(ElsaStatus status) => switch (status) {
    ElsaStatus.success => statusSuccessFg,
    ElsaStatus.warning => statusWarningFg,
    ElsaStatus.danger => statusDangerFg,
    ElsaStatus.info => statusInfoFg,
  };

  /// Fondo tintado de un estado (`color.status.<estado>.bg`).
  Color statusBg(ElsaStatus status) => switch (status) {
    ElsaStatus.success => statusSuccessBg,
    ElsaStatus.warning => statusWarningBg,
    ElsaStatus.danger => statusDangerBg,
    ElsaStatus.info => statusInfoBg,
  };

  /// Zonas de entrenamiento 1–6 (`color.data.zone.*`; la 6 es propuesta).
  List<Color> get dataZones => [
    dataZone1,
    dataZone2,
    dataZone3,
    dataZone4,
    dataZone5,
    dataZone6,
  ];

  @override
  ElsaColors copyWith({
    Color? bgCanvas,
    Color? bgDeep,
    Color? bgSurface,
    Color? bgSurfaceRaised,
    Color? bgSurfaceThird,
    Color? bgSurfaceInset,
    Color? bgOverlay,
    Color? bgSelected,
    Color? bgBrand,
    Color? bgBrandHover,
    Color? bgBrandPressed,
    Color? bgBubbleUser,
    Color? bgBubbleCoach,
    Color? textPrimary,
    Color? textSecondary,
    Color? textOnBrand,
    Color? textBrand,
    Color? borderDefault,
    Color? borderInput,
    Color? borderBrand,
    Color? borderChip,
    Color? stepperLine,
    Color? focus,
    Color? logo,
    Color? scrollbarThumb,
    Color? statusSuccessFg,
    Color? statusSuccessBg,
    Color? statusWarningFg,
    Color? statusWarningBg,
    Color? statusWarningValue,
    Color? statusDangerFg,
    Color? statusDangerBg,
    Color? statusInfoFg,
    Color? statusInfoBg,
    Color? dataPrimary,
    Color? dataHeartRate,
    Color? dataPower,
    Color? dataZone1,
    Color? dataZone2,
    Color? dataZone3,
    Color? dataZone4,
    Color? dataZone5,
    Color? dataZone6,
    Color? dataAxis,
    Color? dataGrid,
    Color? dataBg,
    Color? dataTrack,
    Color? dataReference,
    Color? dataDrop,
  }) {
    return ElsaColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgDeep: bgDeep ?? this.bgDeep,
      bgSurface: bgSurface ?? this.bgSurface,
      bgSurfaceRaised: bgSurfaceRaised ?? this.bgSurfaceRaised,
      bgSurfaceThird: bgSurfaceThird ?? this.bgSurfaceThird,
      bgSurfaceInset: bgSurfaceInset ?? this.bgSurfaceInset,
      bgOverlay: bgOverlay ?? this.bgOverlay,
      bgSelected: bgSelected ?? this.bgSelected,
      bgBrand: bgBrand ?? this.bgBrand,
      bgBrandHover: bgBrandHover ?? this.bgBrandHover,
      bgBrandPressed: bgBrandPressed ?? this.bgBrandPressed,
      bgBubbleUser: bgBubbleUser ?? this.bgBubbleUser,
      bgBubbleCoach: bgBubbleCoach ?? this.bgBubbleCoach,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textOnBrand: textOnBrand ?? this.textOnBrand,
      textBrand: textBrand ?? this.textBrand,
      borderDefault: borderDefault ?? this.borderDefault,
      borderInput: borderInput ?? this.borderInput,
      borderBrand: borderBrand ?? this.borderBrand,
      borderChip: borderChip ?? this.borderChip,
      stepperLine: stepperLine ?? this.stepperLine,
      focus: focus ?? this.focus,
      logo: logo ?? this.logo,
      scrollbarThumb: scrollbarThumb ?? this.scrollbarThumb,
      statusSuccessFg: statusSuccessFg ?? this.statusSuccessFg,
      statusSuccessBg: statusSuccessBg ?? this.statusSuccessBg,
      statusWarningFg: statusWarningFg ?? this.statusWarningFg,
      statusWarningBg: statusWarningBg ?? this.statusWarningBg,
      statusWarningValue: statusWarningValue ?? this.statusWarningValue,
      statusDangerFg: statusDangerFg ?? this.statusDangerFg,
      statusDangerBg: statusDangerBg ?? this.statusDangerBg,
      statusInfoFg: statusInfoFg ?? this.statusInfoFg,
      statusInfoBg: statusInfoBg ?? this.statusInfoBg,
      dataPrimary: dataPrimary ?? this.dataPrimary,
      dataHeartRate: dataHeartRate ?? this.dataHeartRate,
      dataPower: dataPower ?? this.dataPower,
      dataZone1: dataZone1 ?? this.dataZone1,
      dataZone2: dataZone2 ?? this.dataZone2,
      dataZone3: dataZone3 ?? this.dataZone3,
      dataZone4: dataZone4 ?? this.dataZone4,
      dataZone5: dataZone5 ?? this.dataZone5,
      dataZone6: dataZone6 ?? this.dataZone6,
      dataAxis: dataAxis ?? this.dataAxis,
      dataGrid: dataGrid ?? this.dataGrid,
      dataBg: dataBg ?? this.dataBg,
      dataTrack: dataTrack ?? this.dataTrack,
      dataReference: dataReference ?? this.dataReference,
      dataDrop: dataDrop ?? this.dataDrop,
    );
  }

  @override
  ElsaColors lerp(ElsaColors? other, double t) {
    if (other == null) return this;
    return ElsaColors(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      bgDeep: Color.lerp(bgDeep, other.bgDeep, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgSurfaceRaised: Color.lerp(bgSurfaceRaised, other.bgSurfaceRaised, t)!,
      bgSurfaceThird: Color.lerp(bgSurfaceThird, other.bgSurfaceThird, t)!,
      bgSurfaceInset: Color.lerp(bgSurfaceInset, other.bgSurfaceInset, t)!,
      bgOverlay: Color.lerp(bgOverlay, other.bgOverlay, t)!,
      bgSelected: Color.lerp(bgSelected, other.bgSelected, t)!,
      bgBrand: Color.lerp(bgBrand, other.bgBrand, t)!,
      bgBrandHover: Color.lerp(bgBrandHover, other.bgBrandHover, t)!,
      bgBrandPressed: Color.lerp(bgBrandPressed, other.bgBrandPressed, t)!,
      bgBubbleUser: Color.lerp(bgBubbleUser, other.bgBubbleUser, t)!,
      bgBubbleCoach: Color.lerp(bgBubbleCoach, other.bgBubbleCoach, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textOnBrand: Color.lerp(textOnBrand, other.textOnBrand, t)!,
      textBrand: Color.lerp(textBrand, other.textBrand, t)!,
      borderDefault: Color.lerp(borderDefault, other.borderDefault, t)!,
      borderInput: Color.lerp(borderInput, other.borderInput, t)!,
      borderBrand: Color.lerp(borderBrand, other.borderBrand, t)!,
      borderChip: Color.lerp(borderChip, other.borderChip, t)!,
      stepperLine: Color.lerp(stepperLine, other.stepperLine, t)!,
      focus: Color.lerp(focus, other.focus, t)!,
      logo: Color.lerp(logo, other.logo, t)!,
      scrollbarThumb: Color.lerp(scrollbarThumb, other.scrollbarThumb, t)!,
      statusSuccessFg: Color.lerp(statusSuccessFg, other.statusSuccessFg, t)!,
      statusSuccessBg: Color.lerp(statusSuccessBg, other.statusSuccessBg, t)!,
      statusWarningFg: Color.lerp(statusWarningFg, other.statusWarningFg, t)!,
      statusWarningBg: Color.lerp(statusWarningBg, other.statusWarningBg, t)!,
      statusWarningValue: Color.lerp(
        statusWarningValue,
        other.statusWarningValue,
        t,
      )!,
      statusDangerFg: Color.lerp(statusDangerFg, other.statusDangerFg, t)!,
      statusDangerBg: Color.lerp(statusDangerBg, other.statusDangerBg, t)!,
      statusInfoFg: Color.lerp(statusInfoFg, other.statusInfoFg, t)!,
      statusInfoBg: Color.lerp(statusInfoBg, other.statusInfoBg, t)!,
      dataPrimary: Color.lerp(dataPrimary, other.dataPrimary, t)!,
      dataHeartRate: Color.lerp(dataHeartRate, other.dataHeartRate, t)!,
      dataPower: Color.lerp(dataPower, other.dataPower, t)!,
      dataZone1: Color.lerp(dataZone1, other.dataZone1, t)!,
      dataZone2: Color.lerp(dataZone2, other.dataZone2, t)!,
      dataZone3: Color.lerp(dataZone3, other.dataZone3, t)!,
      dataZone4: Color.lerp(dataZone4, other.dataZone4, t)!,
      dataZone5: Color.lerp(dataZone5, other.dataZone5, t)!,
      dataZone6: Color.lerp(dataZone6, other.dataZone6, t)!,
      dataAxis: Color.lerp(dataAxis, other.dataAxis, t)!,
      dataGrid: Color.lerp(dataGrid, other.dataGrid, t)!,
      dataBg: Color.lerp(dataBg, other.dataBg, t)!,
      dataTrack: Color.lerp(dataTrack, other.dataTrack, t)!,
      dataReference: Color.lerp(dataReference, other.dataReference, t)!,
      dataDrop: Color.lerp(dataDrop, other.dataDrop, t)!,
    );
  }
}
