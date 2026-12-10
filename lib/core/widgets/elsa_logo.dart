import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// `Componentes / Marca / Logo` · 46,7 × 26, color `color.logo`
/// (verde en oscuro, negro en claro).
///
/// Usa el logo oficial de `assets/logos/` (el mismo del icono de la app y
/// de la pantalla de arranque). Ese SVG trae un margen transparente
/// simétrico alrededor del dibujo; [height] es la altura del dibujo, sin
/// el margen, para que mida lo mismo que en Penpot.
class ElsaLogo extends StatelessWidget {
  const ElsaLogo({super.key, this.height = 26, this.color});

  /// Altura visible del logo.
  final double height;

  /// Por defecto, `color.logo`.
  final Color? color;

  static const asset = 'assets/logos/elsa-logo-verde-pantalla.svg';

  // Dibujo de 921,3 × 512,2 dentro del viewBox de 938 × 530.
  static const _ratio = 921.34375 / 512.15625;
  static const _bleedX = 938 / 921.34375;
  static const _bleedY = 530 / 512.15625;

  @override
  Widget build(BuildContext context) {
    final width = height * _ratio;
    return Semantics(
      label: 'ELSA',
      image: true,
      child: SizedBox(
        width: width,
        height: height,
        child: OverflowBox(
          minWidth: width * _bleedX,
          maxWidth: width * _bleedX,
          minHeight: height * _bleedY,
          maxHeight: height * _bleedY,
          child: SvgPicture.asset(
            asset,
            colorFilter: ColorFilter.mode(
              color ?? context.elsaColors.logo,
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}

/// Marcas de terceros (sección 9.3): Google y Apple, 24 × 24.
enum ElsaBrandMark { google, apple }

class ElsaBrandLogo extends StatelessWidget {
  const ElsaBrandLogo(this.brand, {super.key});

  final ElsaBrandMark brand;

  @override
  Widget build(BuildContext context) {
    switch (brand) {
      case ElsaBrandMark.google:
        // Círculo blanco 24 (radio 11) con la «G» de 16.
        return Container(
          width: ElsaSize.iconLg,
          height: ElsaSize.iconLg,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: ElsaPalette.neutralWhite,
            borderRadius: BorderRadius.all(Radius.circular(11)),
          ),
          child: SvgPicture.asset(
            'assets/brand/google.svg',
            width: ElsaSize.iconSm,
            height: ElsaSize.iconSm,
          ),
        );
      case ElsaBrandMark.apple:
        return SvgPicture.asset(
          'assets/brand/apple.svg',
          width: ElsaSize.iconLg,
          height: ElsaSize.iconLg,
          colorFilter: ColorFilter.mode(
            context.elsaColors.textPrimary,
            BlendMode.srcIn,
          ),
        );
    }
  }
}
