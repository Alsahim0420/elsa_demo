import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';

/// `Componentes / Avatar / 24` y `/ 84`.
///
/// Circular. Sin foto: fondo `bg.surface-raised` con la inicial en
/// `caption.bold`. El de 84 puede llevar el botón de editar (círculo verde
/// de 32 con lápiz) con [onEdit].
class ElsaAvatar extends StatelessWidget {
  const ElsaAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = small,
    this.onEdit,
    this.borderColor,
  });

  /// Nombre de la persona: da la inicial y el label accesible.
  final String name;
  final ImageProvider? image;

  /// [small] (24) o [large] (84) en el sistema.
  final double size;

  static const double small = 24;
  static const double large = 84;
  final VoidCallback? onEdit;

  /// Borde de 2 (avatares apilados).
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

    final circle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.bgSurfaceRaised,
        shape: BoxShape.circle,
        image: image == null
            ? null
            : DecorationImage(image: image!, fit: BoxFit.cover),
        border: borderColor == null
            ? null
            : Border.all(color: borderColor!, width: ElsaBorderWidth.stepper),
      ),
      child: image == null
          ? Text(initial, style: context.elsaText.captionBold)
          : null,
    );

    final avatar = Semantics(
      label: name,
      image: true,
      child: ExcludeSemantics(child: circle),
    );

    if (onEdit == null) return avatar;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: 0,
            bottom: 0,
            child: ElsaPressable(
              onTap: onEdit,
              semanticLabel: 'Editar foto',
              borderRadius: ElsaRadius.fullAll,
              builder: (context, states) => Container(
                width: ElsaSize.controlSm,
                height: ElsaSize.controlSm,
                decoration: BoxDecoration(
                  color: states.contains(WidgetState.pressed)
                      ? c.bgBrandPressed
                      : c.bgBrand,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  ElsaIcons.pencilSimple,
                  size: ElsaSize.iconSm,
                  color: c.textOnBrand,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Avatares apilados (`Componentes / Avatar / Avatar` · «Apilados»).
///
/// Avatares de 24 con solape −6 y borde 2 del color del canvas; «+N» al final.
class ElsaAvatarStack extends StatelessWidget {
  const ElsaAvatarStack({
    super.key,
    required this.names,
    this.max = 3,
    this.total,
  });

  final List<String> names;

  /// Cuántos avatares mostrar antes del «+N».
  final int max;

  /// Cuántas personas son en total, si [names] trae solo las primeras.
  final int? total;

  static const double _size = 24;
  static const double _overlap = 6;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final shown = names.take(max).toList();
    final rest = (total ?? names.length) - shown.length;
    final items = <Widget>[
      for (final n in shown) ElsaAvatar(name: n, borderColor: c.bgCanvas),
      if (rest > 0)
        Container(
          height: _size,
          constraints: const BoxConstraints(minWidth: _size),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: c.bgSurfaceRaised,
            borderRadius: ElsaRadius.fullAll,
            border: Border.all(
              color: c.bgCanvas,
              width: ElsaBorderWidth.stepper,
            ),
          ),
          child: Center(
            widthFactor: 1,
            child: Text('+$rest', style: context.elsaText.captionBold),
          ),
        ),
    ];

    return Semantics(
      label: [...shown, if (rest > 0) '+$rest'].join(', '),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < items.length; i++)
              Align(
                widthFactor: i == items.length - 1
                    ? 1
                    : (_size - _overlap) / _size,
                alignment: Alignment.centerLeft,
                child: items[i],
              ),
          ],
        ),
      ),
    );
  }
}
