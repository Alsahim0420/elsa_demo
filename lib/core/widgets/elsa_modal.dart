import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';
import 'elsa_progress.dart';

/// `Modal` de los flujos de varios pasos (Penpot · 02 Onboarding: puerta de
/// datos básicos y asistente «Preparar el entreno»).
///
/// Fondo `bg.surface`, radio 10, padding 24 × 16, bloques separados 24.
/// Cabecera: antetítulo opcional `label.caps` `text.secondary` y título
/// 16/600 (separación 4), cerrar (X 16) a la derecha. Debajo, opcionalmente,
/// el indicador de página de [pageCount] puntos, un [message] 14/400
/// `text.secondary`, el [body] (se desplaza si no cabe) y las [actions] en
/// columna (separación 8).
///
/// Con [onBack] aparece CaretLeft 16 antes del título (volver al paso
/// anterior; no está en Penpot, propuesto).
class ElsaModal extends StatelessWidget {
  const ElsaModal({
    super.key,
    required this.title,
    required this.body,
    this.overline,
    this.message,
    this.actions = const [],
    this.onClose,
    this.onBack,
    this.pageCount,
    this.pageIndex = 0,
    this.closeLabel = 'Cerrar',
    this.backLabel = 'Volver',
  });

  final String title;
  final String? overline;
  final String? message;
  final Widget body;
  final List<Widget> actions;

  /// Por defecto cierra la hoja.
  final VoidCallback? onClose;
  final VoidCallback? onBack;

  /// Puntos del indicador de página; sin valor no se muestra.
  final int? pageCount;
  final int pageIndex;
  final String closeLabel;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final close = onClose ?? () => Navigator.of(context).maybePop();

    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onBack != null) ...[
          ElsaPressable(
            onTap: onBack,
            semanticLabel: backLabel,
            borderRadius: ElsaRadius.xsAll,
            builder: (context, _) => SizedBox(
              height: 20,
              child: Icon(
                ElsaIcons.caretLeft,
                size: ElsaSize.iconSm,
                color: c.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: ElsaSpace.space2),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (overline != null) ...[
                Text(
                  overline!.toUpperCase(),
                  style: t.labelCaps.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: ElsaSpace.space1),
              ],
              Semantics(header: true, child: Text(title, style: t.titleMd)),
            ],
          ),
        ),
        const SizedBox(width: ElsaSpace.space2),
        ElsaPressable(
          onTap: close,
          semanticLabel: closeLabel,
          borderRadius: ElsaRadius.xsAll,
          builder: (context, _) =>
              Icon(ElsaIcons.x, size: ElsaSize.iconSm, color: c.textPrimary),
        ),
      ],
    );

    final blocks = <Widget>[
      header,
      if (pageCount != null)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ElsaPageIndicator(count: pageCount!, index: pageIndex),
        ),
      if (message != null)
        Text(message!, style: t.bodySm.copyWith(color: c.textSecondary)),
      Flexible(child: SingleChildScrollView(child: body)),
      if (actions.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(height: ElsaSpace.space2),
              actions[i],
            ],
          ],
        ),
    ];

    return Material(
      color: c.bgSurface,
      borderRadius: ElsaRadius.mdAll,
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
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
              for (var i = 0; i < blocks.length; i++) ...[
                if (i > 0) const SizedBox(height: ElsaSpace.space6),
                blocks[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Abre un [ElsaModal] desde abajo, separado 8 de los bordes, con el velo
/// `bg.overlay` (como «Error de guardado» del asistente en móvil). Ancho
/// máximo `ElsaSize.formMaxWidth`; se ajusta al teclado.
Future<T?> showElsaModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  final reduce = ElsaMotion.reduce(context);
  return showModalBottomSheet<T>(
    context: context,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(ElsaSpace.space2),
          child: PopScope(canPop: dismissible, child: builder(context)),
        ),
      ),
    ),
    isDismissible: dismissible,
    enableDrag: false,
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
