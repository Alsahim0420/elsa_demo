import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_pressable.dart';

/// Tamaño del enlace en línea.
enum ElsaTextLinkSize {
  /// `body.sm` (14/400): «Regístrate», «Inicia sesión».
  body,

  /// `label` (12/400): enlaces legales bajo los formularios.
  small,
}

/// Enlace en línea en `text.brand`, sin subrayado (Penpot: pies de las
/// pantallas de acceso y enlaces a Términos y Privacidad).
///
/// Para el enlace subrayado neutro («¿Olvidaste tu contraseña?», «Volver»)
/// se usa [ElsaButtonVariant.text].
class ElsaTextLink extends StatelessWidget {
  const ElsaTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = ElsaTextLinkSize.body,
  });

  final String label;
  final VoidCallback? onPressed;
  final ElsaTextLinkSize size;

  @override
  Widget build(BuildContext context) {
    final t = context.elsaText;
    final base = size == ElsaTextLinkSize.body ? t.bodySm : t.label;
    return Semantics(
      link: true,
      child: ElsaPressable(
        onTap: onPressed,
        isButton: false,
        semanticLabel: label,
        borderRadius: ElsaRadius.xsAll,
        builder: (context, states) => Text(
          label,
          style: base.copyWith(
            color: context.elsaColors.textBrand,
            decoration: states.contains(WidgetState.hovered)
                ? TextDecoration.underline
                : null,
            decorationColor: context.elsaColors.textBrand,
          ),
        ),
      ),
    );
  }
}
