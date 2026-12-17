import 'package:material_ui/material_ui.dart';

/// Iconos de la biblioteca de Penpot (sección 08 · Phosphor Regular), con el
/// mismo nombre que en Penpot (`Iconos / CaretRight` → [caretRight]).
///
/// La fuente Phosphor Regular (MIT) va en `assets/fonts/`. No se usa el
/// paquete `phosphor_flutter` porque su versión 2.1.0 extiende `IconData`,
/// que desde Flutter 3.50 es `final` y no compila.
///
/// Úsalos con el widget `Icon` y un tamaño `ElsaSize.icon*`.
abstract final class ElsaIcons {
  static const _family = 'PhosphorRegular';

  static const batteryFull = IconData(0xe0c0, fontFamily: _family);
  static const bell = IconData(0xe0ce, fontFamily: _family);
  static const bicycle = IconData(0xe0d6, fontFamily: _family);
  static const bookmarkSimple = IconData(0xe0ea, fontFamily: _family);
  static const calendarDots = IconData(0xe7b4, fontFamily: _family);
  static const caretDown = IconData(0xe136, fontFamily: _family);
  static const caretLeft = IconData(
    0xe138,
    fontFamily: _family,
    matchTextDirection: true,
  );
  static const caretRight = IconData(
    0xe13a,
    fontFamily: _family,
    matchTextDirection: true,
  );
  static const caretUp = IconData(0xe13c, fontFamily: _family);
  static const chartBar = IconData(0xe150, fontFamily: _family);
  static const chartLineUp = IconData(0xe156, fontFamily: _family);
  static const chatCircleDots = IconData(0xe16c, fontFamily: _family);
  static const check = IconData(0xe182, fontFamily: _family);
  static const checkCircle = IconData(0xe184, fontFamily: _family);
  static const dotsThreeOutline = IconData(0xe204, fontFamily: _family);
  static const envelopeSimple = IconData(0xe218, fontFamily: _family);
  static const eye = IconData(0xe220, fontFamily: _family);
  static const eyeSlash = IconData(0xe224, fontFamily: _family);
  static const flagBanner = IconData(0xe622, fontFamily: _family);
  static const forkKnife = IconData(0xe262, fontFamily: _family);
  static const handHeart = IconData(0xe810, fontFamily: _family);
  static const handsClapping = IconData(0xe6a0, fontFamily: _family);
  static const heart = IconData(0xe2a8, fontFamily: _family);
  static const house = IconData(0xe2c2, fontFamily: _family);
  static const image = IconData(0xe2ca, fontFamily: _family);
  static const info = IconData(0xe2ce, fontFamily: _family);
  static const lock = IconData(0xe2fa, fontFamily: _family);
  static const magnifyingGlass = IconData(0xe30c, fontFamily: _family);
  static const mapPin = IconData(0xe316, fontFamily: _family);
  static const medal = IconData(0xe320, fontFamily: _family);
  static const moon = IconData(0xe330, fontFamily: _family);
  static const moonStars = IconData(0xe58e, fontFamily: _family);
  static const paperPlaneTilt = IconData(
    0xe398,
    fontFamily: _family,
    matchTextDirection: true,
  );
  static const pencilSimple = IconData(0xe3b4, fontFamily: _family);
  static const personSimpleBike = IconData(0xe734, fontFamily: _family);
  static const personSimpleRun = IconData(0xe730, fontFamily: _family);
  static const play = IconData(0xe3d0, fontFamily: _family);
  static const minus = IconData(0xe32a, fontFamily: _family);
  static const plus = IconData(0xe3d4, fontFamily: _family);
  static const shareNetwork = IconData(0xe408, fontFamily: _family);
  static const signIn = IconData(
    0xe428,
    fontFamily: _family,
    matchTextDirection: true,
  );
  static const star = IconData(0xe46a, fontFamily: _family);
  static const stop = IconData(0xe46c, fontFamily: _family);
  static const sun = IconData(0xe472, fontFamily: _family);
  static const tray = IconData(0xe4aa, fontFamily: _family);
  static const trophy = IconData(0xe67e, fontFamily: _family);
  static const usersThree = IconData(0xe68e, fontFamily: _family);
  static const warning = IconData(0xe4e0, fontFamily: _family);
  static const warningCircle = IconData(0xe4e2, fontFamily: _family);
  static const whatsappLogo = IconData(0xe5d0, fontFamily: _family);
  static const wifiSlash = IconData(0xe4f2, fontFamily: _family);
  static const x = IconData(0xe4f6, fontFamily: _family);

  // Club ELSA (tienda y beneficios).
  static const clock = IconData(0xe19a, fontFamily: _family);
  static const coins = IconData(0xe78e, fontFamily: _family);
  static const copy = IconData(0xe1ca, fontFamily: _family);
  static const crown = IconData(0xe614, fontFamily: _family);
  static const gift = IconData(0xe276, fontFamily: _family);
  static const hourglass = IconData(0xe2b2, fontFamily: _family);
  static const package = IconData(0xe390, fontFamily: _family);
  static const receipt = IconData(0xe3ec, fontFamily: _family);
  static const shoppingCart = IconData(0xe41e, fontFamily: _family);
  static const storefront = IconData(0xe470, fontFamily: _family);
  static const tag = IconData(0xe478, fontFamily: _family);
  static const ticket = IconData(0xe490, fontFamily: _family);
  static const truck = IconData(0xe4b4, fontFamily: _family);
}
