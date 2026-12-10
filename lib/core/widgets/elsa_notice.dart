import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_button.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';

/// Estados de `Componentes / Aviso / Aviso`.
enum ElsaNoticeKind { success, warning, danger, info, comingSoon }

/// `Componentes / Aviso / Aviso`.
///
/// Tint del estado, radio 10, padding 8 × 16, `label.medium` en el color del
/// estado. «Muy pronto» usa el fondo `status.success.bg` al 60 %.
class ElsaNotice extends StatelessWidget {
  const ElsaNotice({super.key, required this.message, required this.kind});

  final String message;
  final ElsaNoticeKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final (bg, fg) = switch (kind) {
      ElsaNoticeKind.success => (c.statusSuccessBg, c.statusSuccessFg),
      ElsaNoticeKind.warning => (c.statusWarningBg, c.statusWarningFg),
      ElsaNoticeKind.danger => (c.statusDangerBg, c.statusDangerFg),
      ElsaNoticeKind.info => (c.statusInfoBg, c.statusInfoFg),
      ElsaNoticeKind.comingSoon => (
        c.statusSuccessBg.withValues(alpha: ElsaOpacity.disabled),
        c.statusSuccessFg,
      ),
    };

    return Semantics(
      liveRegion: kind == ElsaNoticeKind.danger,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: ElsaSize.controlSm),
        padding: const EdgeInsets.symmetric(
          horizontal: ElsaSpace.space4,
          vertical: ElsaSpace.space2,
        ),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(color: bg, borderRadius: ElsaRadius.mdAll),
        child: Text(
          message,
          style: context.elsaText.labelMedium.copyWith(color: fg),
        ),
      ),
    );
  }
}

/// Aviso destacado con título (p. ej. «Te invitó Laura Martínez» al crear
/// cuenta con código de referido).
///
/// Fondo `bg.selected`, radio 10, padding 12 × 16, título 14/600
/// `text.primary` y mensaje `label` en `text.secondary`, separación 4.
class ElsaHighlightNotice extends StatelessWidget {
  const ElsaHighlightNotice({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: ElsaSpace.space4,
          vertical: ElsaSpace.space3,
        ),
        decoration: BoxDecoration(
          color: c.bgSelected,
          borderRadius: ElsaRadius.mdAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: t.bodySmSemibold),
            const SizedBox(height: ElsaSpace.space1),
            Text(message, style: t.label.copyWith(color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}

/// `Componentes / Aviso / Toast`.
///
/// Fondo `bg.surface-raised`, radio 10, padding 12 × 16, separación 8:
/// icono 16 del estado + texto 14/500 + cerrar (X 16).
class ElsaToast extends StatelessWidget {
  const ElsaToast({
    super.key,
    required this.message,
    this.status = ElsaStatus.success,
    this.onClose,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final ElsaStatus status;
  final VoidCallback? onClose;

  /// Acción del aviso (SD 11.30 · «acción en el aviso»): botón `text` 32
  /// debajo del aviso, separado 4 (p. ej. «Deshacer · 72h»).
  final String? actionLabel;
  final VoidCallback? onAction;

  static IconData _icon(ElsaStatus s) => switch (s) {
    ElsaStatus.success => ElsaIcons.checkCircle,
    ElsaStatus.warning => ElsaIcons.warning,
    ElsaStatus.danger => ElsaIcons.warningCircle,
    ElsaStatus.info => ElsaIcons.info,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final toast = Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: ElsaSpace.space4,
          vertical: ElsaSpace.space3,
        ),
        decoration: BoxDecoration(
          color: c.bgSurfaceRaised,
          borderRadius: ElsaRadius.mdAll,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                _icon(status),
                size: ElsaSize.iconSm,
                color: c.statusFg(status),
              ),
            ),
            const SizedBox(width: ElsaSpace.space2),
            Expanded(
              child: Text(message, style: context.elsaText.bodySmMedium),
            ),
            if (onClose != null) ...[
              const SizedBox(width: ElsaSpace.space2),
              ElsaPressable(
                onTap: onClose,
                semanticLabel: 'Cerrar aviso',
                borderRadius: ElsaRadius.xsAll,
                builder: (context, _) => Icon(
                  ElsaIcons.x,
                  size: ElsaSize.iconSm,
                  color: c.textPrimary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
    final label = actionLabel;
    if (label == null) return toast;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        toast,
        const SizedBox(height: ElsaSpace.space1),
        ElsaButton(
          label: label,
          variant: ElsaButtonVariant.text,
          onPressed: onAction,
        ),
      ],
    );
  }
}

/// Muestra un [ElsaToast] durante 4 s: arriba en móvil, abajo a la derecha
/// en escritorio (≥ `bp.lg`). Entra con fundido + subida, sale con fundido.
/// Con [actionLabel], la acción va debajo; al tocarla se cierra el aviso.
void showElsaToast(
  BuildContext context, {
  required String message,
  ElsaStatus status = ElsaStatus.success,
  Duration duration = const Duration(seconds: 4),
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late OverlayEntry entry;
  final closed = Completer<void>();

  void remove() {
    if (!closed.isCompleted) {
      closed.complete();
      entry.remove();
    }
  }

  entry = OverlayEntry(
    builder: (context) => _ToastHost(
      message: message,
      status: status,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
      onDismissed: remove,
    ),
  );
  overlay.insert(entry);
}

class _ToastHost extends StatefulWidget {
  const _ToastHost({
    required this.message,
    required this.status,
    required this.duration,
    required this.onDismissed,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final ElsaStatus status;
  final Duration duration;
  final VoidCallback onDismissed;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: ElsaMotion.normal,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(widget.duration, _close);
  }

  Future<void> _close() async {
    _timer?.cancel();
    if (!mounted) return;
    await _controller.reverse();
    widget.onDismissed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= ElsaBreakpoint.lg;
    final reduce = ElsaMotion.reduce(context);
    _controller.duration = reduce ? ElsaMotion.instant : ElsaMotion.normal;
    final curved = CurvedAnimation(
      parent: _controller,
      curve: ElsaMotion.enter,
      reverseCurve: ElsaMotion.exit,
    );

    Widget toast = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: ElsaToast(
        message: widget.message,
        status: widget.status,
        onClose: _close,
        actionLabel: widget.actionLabel,
        onAction: widget.onAction == null
            ? null
            : () {
                widget.onAction!();
                _close();
              },
      ),
    );
    toast = FadeTransition(opacity: curved, child: toast);
    if (!reduce) {
      toast = SlideTransition(
        position: Tween(
          begin: Offset(0, desktop ? 0.2 : -0.2),
          end: Offset.zero,
        ).animate(curved),
        child: toast,
      );
    }

    return SafeArea(
      // Material transparente: da el DefaultTextStyle correcto en el overlay.
      child: Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: desktop ? Alignment.bottomRight : Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(ElsaSpace.space4),
            child: toast,
          ),
        ),
      ),
    );
  }
}
