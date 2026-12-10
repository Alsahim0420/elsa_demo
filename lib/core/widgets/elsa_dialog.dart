import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_button.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';

/// `Componentes / Modal / Dialog`.
///
/// Fondo `bg.surface`, radio 10, padding 24 × 16, separación 24. Cabecera
/// con título 16/600 y cerrar (X 16). Acciones en columna (separación 8):
/// primaria a ancho completo y una acción de texto. Margen 8, ancho máx. 400.
class ElsaDialog extends StatelessWidget {
  const ElsaDialog({
    super.key,
    required this.title,
    this.message,
    this.content,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.onClose,
  });

  final String title;
  final String? message;

  /// Contenido libre bajo el mensaje.
  final Widget? content;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// Por defecto cierra el diálogo.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final close = onClose ?? () => Navigator.of(context).maybePop();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(ElsaSpace.space2),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Material(
            color: c.bgSurface,
            borderRadius: ElsaRadius.mdAll,
            child: Semantics(
              scopesRoute: true,
              explicitChildNodes: true,
              namesRoute: true,
              label: title,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ElsaSpace.space4,
                  vertical: ElsaSpace.space6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(title, style: t.titleMd)),
                        const SizedBox(width: ElsaSpace.space4),
                        ElsaPressable(
                          onTap: close,
                          semanticLabel: 'Cerrar',
                          borderRadius: ElsaRadius.xsAll,
                          builder: (context, _) => Icon(
                            ElsaIcons.x,
                            size: ElsaSize.iconSm,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    if (message != null) ...[
                      const SizedBox(height: ElsaSpace.space6),
                      Text(message!, style: t.bodySm),
                    ],
                    if (content != null) ...[
                      const SizedBox(height: ElsaSpace.space6),
                      content!,
                    ],
                    if (primaryLabel != null || secondaryLabel != null) ...[
                      const SizedBox(height: ElsaSpace.space6),
                      Column(
                        children: [
                          if (primaryLabel != null)
                            ElsaButton(
                              label: primaryLabel!,
                              onPressed: onPrimary,
                              expand: true,
                            ),
                          if (primaryLabel != null && secondaryLabel != null)
                            const SizedBox(height: ElsaSpace.space2),
                          if (secondaryLabel != null)
                            ElsaButton(
                              label: secondaryLabel!,
                              onPressed: onSecondary,
                              variant: ElsaButtonVariant.text,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Abre un diálogo con la coreografía de la sección 06: velo 0 → 70 % y
/// panel 0,96 → 1 con fundido, 250 ms enter; sale con exit. Con movimiento
/// reducido, solo fundido de 100 ms.
Future<T?> showElsaDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final reduce = ElsaMotion.reduce(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Cerrar',
    barrierColor: context.elsaColors.bgOverlay,
    transitionDuration: reduce ? ElsaMotion.instant : ElsaMotion.normal,
    pageBuilder: (context, _, _) => builder(context),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: ElsaMotion.enter,
        reverseCurve: ElsaMotion.exit,
      );
      final faded = FadeTransition(opacity: curved, child: child);
      if (reduce) return faded;
      return ScaleTransition(
        scale: Tween(begin: 0.96, end: 1.0).animate(curved),
        child: faded,
      );
    },
  );
}
