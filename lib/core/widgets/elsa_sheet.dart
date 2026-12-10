import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// `Hoja inferior` (Penpot · bloque B7).
///
/// Fondo `bg.surface-raised`, radio 10 arriba, padding 24 · 16, separación
/// 16. Título `title.md` y mensaje `body.sm` en `text.secondary`.
class ElsaSheet extends StatelessWidget {
  const ElsaSheet({
    super.key,
    required this.title,
    this.message,
    this.children = const [],
  });

  final String title;
  final String? message;

  /// Contenido bajo el mensaje, separado 16.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final items = <Widget>[
      Semantics(header: true, child: Text(title, style: t.titleMd)),
      if (message != null)
        Text(message!, style: t.bodySm.copyWith(color: c.textSecondary)),
      ...children,
    ];
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: c.bgSurfaceRaised,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(ElsaRadius.md),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            ElsaSpace.space4,
            ElsaSpace.space6,
            ElsaSpace.space4,
            ElsaSpace.space6,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: ElsaSpace.space4),
                items[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Abre una [ElsaSheet] desde abajo con el velo `bg.overlay`.
///
/// Con [dismissible] en `false` no se cierra al tocar fuera ni al arrastrar
/// (p. ej. aceptar términos es obligatorio para seguir).
Future<T?> showElsaSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  final reduce = ElsaMotion.reduce(context);
  return showModalBottomSheet<T>(
    context: context,
    builder: (context) =>
        PopScope(canPop: dismissible, child: builder(context)),
    isDismissible: dismissible,
    enableDrag: dismissible,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0x00000000),
    elevation: 0,
    barrierColor: context.elsaColors.bgOverlay,
    constraints: const BoxConstraints(maxWidth: ElsaSize.formMaxWidth),
    sheetAnimationStyle: AnimationStyle(
      duration: reduce ? ElsaMotion.instant : ElsaMotion.normal,
      reverseDuration: reduce ? ElsaMotion.instant : ElsaMotion.fast,
      curve: ElsaMotion.enter,
      reverseCurve: ElsaMotion.exit,
    ),
  );
}
