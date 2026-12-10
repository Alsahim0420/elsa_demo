import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// `Aviso de la gráfica (SD 11.18)`.
///
/// Globo `bg.surface-raised` con borde 1 `border.default`, radio 10 y
/// padding 12, de hasta 280 de ancho: título 14/600 y mensaje 12
/// `text.secondary` con separación 4.
class ElsaChartNotice extends StatelessWidget {
  const ElsaChartNotice({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  static const double maxWidth = 280;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        padding: const EdgeInsets.all(ElsaSpace.space3),
        decoration: BoxDecoration(
          color: c.bgSurfaceRaised,
          borderRadius: ElsaRadius.mdAll,
          border: Border.all(color: c.borderDefault),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: t.bodySmSemibold),
            const SizedBox(height: ElsaSpace.space1),
            Text(message, style: t.caption.copyWith(color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}

/// Muestra [ElsaChartNotice] bajo [anchor]; se cierra tocando fuera.
Future<void> showElsaChartNotice({
  required BuildContext context,
  required BuildContext anchor,
  required String title,
  required String message,
}) {
  final box = anchor.findRenderObject()! as RenderBox;
  final overlay =
      Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  final rect = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
  final reduce = ElsaMotion.reduce(context);
  final maxLeft =
      overlay.size.width - ElsaChartNotice.maxWidth - ElsaSpace.space4;

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Cerrar',
    barrierColor: const Color(0x00000000),
    transitionDuration: reduce ? ElsaMotion.instant : ElsaMotion.fast,
    pageBuilder: (_, _, _) => Stack(
      children: [
        Positioned(
          top: rect.bottom + ElsaSpace.space1,
          left: rect.left.clamp(
            ElsaSpace.space4,
            maxLeft < ElsaSpace.space4 ? ElsaSpace.space4 : maxLeft,
          ),
          right: ElsaSpace.space4,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: ElsaChartNotice(title: title, message: message),
          ),
        ),
      ],
    ),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: ElsaMotion.enter,
        reverseCurve: ElsaMotion.exit,
      ),
      child: child,
    ),
  );
}
