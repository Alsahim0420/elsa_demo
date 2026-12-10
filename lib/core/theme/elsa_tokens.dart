// Tokens base de ELSA 360, tomados del set `ELSA/Base` de Penpot
// (archivo Elsa360 · página «Sistema de diseño»).
//
// Regla: cada constante conserva el nombre del token de Penpot en camelCase
// (`space.2_5` → `ElsaSpace.space2_5`, `size.control.lg` → `ElsaSize.controlLg`).
// Lo que no está aquí no se inventa: se le pide a diseño.

// Los nombres con guion bajo (`space0_5`) reproducen el token tal cual.
// ignore_for_file: constant_identifier_names

import 'package:material_ui/material_ui.dart';

/// Paleta base (`color.neutral.*`, `color.brand.*`, `color.integration.*`).
///
/// En la UI se usan los colores semánticos de `ElsaColors`; la paleta base
/// solo se usa directamente para marcas de terceros.
abstract final class ElsaPalette {
  static const neutralBlack = Color(0xFF030700);
  static const neutral20 = Color(0xFF14180F);
  static const neutral25 = Color(0xFF1F2418);
  static const neutral29 = Color(0xFF292D25);
  static const neutral30 = Color(0xFF2A3122);
  static const neutral47 = Color(0xFF5F645B);
  static const neutral53 = Color(0xFF696D66);
  static const neutral58 = Color(0xFF848880);
  static const neutral70 = Color(0xFF9AA293);
  static const neutral90 = Color(0xFFDCDFD9);
  static const neutral94 = Color(0xFFE9ECE7);
  static const neutral96 = Color(0xFFF0F2ED);
  static const neutral97 = Color(0xFFF4F6F2);
  static const neutralWhite = Color(0xFFFFFFFF);

  static const brand400 = Color(0xFF60EB00);
  static const brand500 = Color(0xFF54CF00);
  static const brand600 = Color(0xFF47AD00);
  static const brand800 = Color(0xFF266702);
  static const brandTint = Color(0xFF2C3B1E);
  static const brandTintLight = Color(0xFFD9F4C7);

  static const integrationStrava = Color(0xFFFC5200);
  static const integrationWahoo = Color(0xFF00A5DF);
  static const integrationGarmin = Color(0xFF000000);
  static const integrationZwift = Color(0xFFFB6418);
  static const integrationRouvy = Color(0xFFFCCD00);
  static const integrationBkool = Color(0xFFF5EB41);
  static const integrationMywhoosh = Color(0xFFE3A200);
  static const integrationIgpsport = Color(0xFFFF4F23);
}

/// Espaciado (`space.*`), escala de 4 px.
abstract final class ElsaSpace {
  static const double space0 = 0;
  static const double space0_5 = 2;
  static const double space1 = 4;
  static const double space1_5 = 6;
  static const double space2 = 8;
  static const double space2_5 = 10;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 20;
  static const double space6 = 24;
  static const double space8 = 32;
  static const double space12 = 48;
}

/// Radios (`radius.*`).
abstract final class ElsaRadius {
  static const double none = 0;
  static const double xs = 4;
  static const double md = 10;
  static const double lg = 12;
  static const double xl = 24;
  static const double full = 9999;

  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));
}

/// Tamaños (`size.*`).
abstract final class ElsaSize {
  static const double controlLg = 48;
  static const double controlMd = 40;
  static const double controlSm = 32;
  static const double iconXs = 12;
  static const double iconSm = 16;
  static const double iconMd = 18;
  static const double iconLg = 24;
  static const double iconXl = 40;
  static const double touch = 44;
  static const double appBar = 56;
  static const double titleBar = 48;
  static const double bottomNav = 74;
  static const double sidebar = 256;

  /// Ancho máximo de la columna de formularios en escritorio (pantallas de
  /// «01 · Acceso» a 1280). No es un token de Penpot: sale de las medidas.
  static const double formMaxWidth = 560;

  /// Alto del logo en la cabecera de acceso (Penpot · B1).
  static const double logoAuth = 42;
}

/// Grosor de bordes (`border.width.*`). `default` es palabra reservada en
/// Dart, por eso `border.width.default` se llama [defaultWidth].
abstract final class ElsaBorderWidth {
  static const double defaultWidth = 1;
  static const double chip = 1.5;
  static const double stepper = 2;
  static const double focus = 2;
}

/// Opacidades (`opacity.*`).
abstract final class ElsaOpacity {
  static const double dataFill = 0.4;
  static const double inactive = 0.5;
  static const double disabled = 0.6;
  static const double muted = 0.7;
  static const double scrim = 0.7;
}

/// Capas (`z.*`).
abstract final class ElsaZ {
  static const int base = 0;
  static const int sticky = 10;
  static const int dropdown = 40;
  static const int overlay = 50;
  static const int toast = 60;
}

/// Puntos de corte en px de ancho de ventana (`bp.*`, mobile first).
/// `bp.2xl` y `bp.3xl` se llaman [xl2] y [xl3].
abstract final class ElsaBreakpoint {
  static const double compact = 0;
  static const double mobile = 360;
  static const double sm = 640;
  static const double md = 768;
  static const double lg = 1024;
  static const double xl = 1280;
  static const double xl2 = 1536;
  static const double xl3 = 1920;
}

/// Familias tipográficas (`font.family.*`).
abstract final class ElsaFontFamily {
  /// `font.family.display`: títulos y cifras.
  static const display = 'Archivo';

  /// `font.family.ui`: todo lo demás.
  static const ui = 'Inter';

  /// No es un token. Varias tipografías de la biblioteca de Penpot
  /// (label.medium, title.md, button, caption…) usan Inter Tight.
  static const uiTight = 'Inter Tight';
}

/// Pesos (`font.weight.*`).
abstract final class ElsaFontWeight {
  static const regular = FontWeight.w400;
  static const medium = FontWeight.w500;
  static const semibold = FontWeight.w600;
  static const bold = FontWeight.w700;
  static const extrabold = FontWeight.w800;
  static const black = FontWeight.w900;
}

/// Tamaños de letra (`font.size.*`). Nada por debajo de 11.
abstract final class ElsaFontSize {
  static const double size11 = 11;
  static const double size12 = 12;
  static const double size14 = 14;
  static const double size15 = 15;
  static const double size16 = 16;
  static const double size18 = 18;
  static const double size20 = 20;
  static const double size24 = 24;
  static const double size30 = 30;
  static const double size32 = 32;
}

/// Movimiento (`motion.duration.*` y curvas `motion.easing.*` de la sección 06).
///
/// Si el sistema pide reducir movimiento, solo fundidos de 100 ms, sin
/// desplazamientos ni escalas, y gráficas sin animación: usa [reduce] y
/// [durationOf].
abstract final class ElsaMotion {
  /// Presionado, cambios de color.
  static const instant = Duration(milliseconds: 100);

  /// Chips, checkbox, segmented, navegación.
  static const fast = Duration(milliseconds: 150);

  /// Por defecto: fundidos, modales, expandir y colapsar.
  static const normal = Duration(milliseconds: 250);

  /// Cambio de pantalla, onboarding.
  static const slow = Duration(milliseconds: 350);

  /// Dibujo de gráficas y barras de progreso.
  static const chart = Duration(milliseconds: 600);

  /// Esqueleto y «coach escribiendo».
  static const loop = Duration(milliseconds: 1200);

  /// `motion.easing.standard` · cubic-bezier(0.2, 0, 0, 1).
  static const Curve standard = Cubic(0.2, 0, 0, 1);

  /// `motion.easing.enter` · cubic-bezier(0, 0, 0, 1).
  static const Curve enter = Cubic(0, 0, 0, 1);

  /// `motion.easing.exit` · cubic-bezier(0.3, 0, 1, 1).
  static const Curve exit = Cubic(0.3, 0, 1, 1);

  /// `motion.easing.fade` · ease.
  static const Curve fade = Curves.ease;

  /// `true` si el sistema pide reducir movimiento.
  static bool reduce(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// La duración a usar: [instant] si se reduce movimiento.
  static Duration durationOf(BuildContext context, Duration duration) =>
      reduce(context) ? instant : duration;
}
