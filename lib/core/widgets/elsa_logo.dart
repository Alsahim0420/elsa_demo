import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// `Componentes / Marca / Logo` · 46,7 × 26, color `color.logo`
/// (verde en oscuro, negro en claro).
class ElsaLogo extends StatelessWidget {
  const ElsaLogo({super.key, this.height = 26, this.color});

  final double height;

  /// Por defecto, `color.logo`.
  final Color? color;

  static const _ratio = 46.719 / 26;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'ELSA',
      image: true,
      child: SvgPicture.asset(
        'assets/brand/elsa_logo.svg',
        height: height,
        width: height * _ratio,
        colorFilter: ColorFilter.mode(
          color ?? context.elsaColors.logo,
          BlendMode.srcIn,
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
