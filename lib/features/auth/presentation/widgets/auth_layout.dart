import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Marco de las pantallas de acceso: lienzo, columna de 328 en móvil y de
/// hasta 560 centrada en escritorio, padding 32 arriba, bloques separados 24.
///
/// Con [onBack] muestra «Volver» (botón text) arriba a la izquierda.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.children, this.onBack});

  final List<Widget> children;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      if (onBack != null)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ElsaButton(
            label: context.strings.back,
            variant: ElsaButtonVariant.text,
            onPressed: onBack,
          ),
        ),
      ...children,
    ];
    return Scaffold(
      backgroundColor: context.elsaColors.bgCanvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            ElsaSpace.space4,
            ElsaSpace.space8,
            ElsaSpace.space4,
            ElsaSpace.space8,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ElsaSize.formMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(height: ElsaSpace.space6),
                    items[i],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Columna con separación fija entre hijos (16 por defecto: campos de un
/// formulario).
class AuthGap extends StatelessWidget {
  const AuthGap({
    super.key,
    required this.children,
    this.gap = ElsaSpace.space4,
  });

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) SizedBox(height: gap),
        children[i],
      ],
    ],
  );
}
