import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_button.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';

/// Cabecera de la `Hoja inferior (SD 11.20)` de Notificaciones (NOT-001 y
/// NOT-005): icono opcional, título 16/600, acción `text` opcional
/// («Marcar todas») y cerrar (X 24). Separación 8.
class ElsaSheetHeader extends StatelessWidget {
  const ElsaSheetHeader({
    super.key,
    required this.title,
    required this.closeLabel,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.onClose,
  });

  final String title;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Por defecto cierra la hoja.
  final VoidCallback? onClose;
  final String closeLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final action = actionLabel;
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: ElsaSize.iconLg, color: c.textPrimary),
          const SizedBox(width: ElsaSpace.space2),
        ],
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: context.elsaText.titleMd,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (action != null) ...[
          const SizedBox(width: ElsaSpace.space2),
          // Cede espacio en teléfonos pequeños (el texto se recorta).
          Flexible(
            child: ElsaButton(
              label: action,
              variant: ElsaButtonVariant.text,
              onPressed: onAction,
            ),
          ),
        ],
        const SizedBox(width: ElsaSpace.space2),
        ElsaPressable(
          onTap: onClose ?? () => Navigator.of(context).maybePop(),
          semanticLabel: closeLabel,
          borderRadius: ElsaRadius.xsAll,
          builder: (context, _) =>
              Icon(ElsaIcons.x, size: ElsaSize.iconLg, color: c.textPrimary),
        ),
      ],
    );
  }
}

/// `Hoja inferior (SD 11.20)` con cabecera: fondo `bg.surface-raised`,
/// radio 10 arriba, padding 24 × 16, separación 16. Con [scrollable] el
/// [body] ocupa hasta el 85 % de la pantalla y se desplaza.
class ElsaHeaderSheet extends StatelessWidget {
  const ElsaHeaderSheet({
    super.key,
    required this.header,
    required this.body,
    this.scrollable = false,
  });

  final Widget header;
  final Widget body;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            ElsaSpace.space4,
            ElsaSpace.space6,
            ElsaSpace.space4,
            0,
          ),
          child: header,
        ),
        const SizedBox(height: ElsaSpace.space4),
        if (scrollable)
          Flexible(child: body)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ElsaSpace.space4,
              0,
              ElsaSpace.space4,
              ElsaSpace.space6,
            ),
            child: body,
          ),
      ],
    );
    if (scrollable) {
      content = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: height * 0.85),
        child: content,
      );
    }
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.elsaColors.bgSurfaceRaised,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(ElsaRadius.md),
        ),
      ),
      child: SafeArea(top: false, child: content),
    );
  }
}

/// Encabezado de un grupo de la bandeja («Hoy», «Ayer»…; propuesto: Penpot
/// no agrupa). `label.caps` en `text.secondary`.
class ElsaGroupHeader extends StatelessWidget {
  const ElsaGroupHeader({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: ElsaSpace.space2,
      bottom: ElsaSpace.space1,
    ),
    child: Semantics(
      header: true,
      child: Text(
        label.toUpperCase(),
        style: context.elsaText.labelCaps.copyWith(
          color: context.elsaColors.textSecondary,
        ),
      ),
    ),
  );
}

/// Acción en línea de un [ElsaNotificationItem].
class ElsaNotificationActions {
  const ElsaNotificationActions({
    required this.acceptLabel,
    required this.declineLabel,
    required this.onAccept,
    required this.onDecline,
  });

  final String acceptLabel;
  final String declineLabel;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
}

/// `Ítem de la bandeja` (NOT-005): punto de no leído 8 (`text.brand`; sin
/// punto si está leída), separación 12 y el texto en columna (separación
/// 4): título 14/700, cuerpo 14/400 `text.secondary`, «hace 5 min» 11/500,
/// Aceptar (`secondary`) y Rechazar (`text`), y «Nueva» 11/500 verde.
/// Padding vertical 12.
///
/// Propuesto: [status] («Aceptada») en lugar de las acciones ya
/// respondidas y [unavailable] (cuerpo en cursiva y sin acciones).
class ElsaNotificationItem extends StatelessWidget {
  const ElsaNotificationItem({
    super.key,
    required this.title,
    required this.age,
    this.body,
    this.unread = false,
    this.newLabel,
    this.actions,
    this.status,
    this.unavailable = false,
    this.semanticLabel,
    this.onTap,
  });

  final String title;
  final String? body;
  final String age;
  final bool unread;

  /// «Nueva» (solo sin leer).
  final String? newLabel;
  final ElsaNotificationActions? actions;
  final String? status;
  final bool unavailable;
  final String? semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final a = actions;
    final lines = <Widget>[
      Text(title, style: t.bodySmBold.copyWith(color: c.textPrimary)),
      if (body != null)
        Text(
          body!,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: t.bodySm.copyWith(
            color: c.textSecondary,
            fontStyle: unavailable ? FontStyle.italic : null,
          ),
        ),
      Text(age, style: t.caption.copyWith(color: c.textSecondary)),
      if (a != null)
        Padding(
          padding: const EdgeInsets.only(top: ElsaSpace.space1),
          child: Wrap(
            spacing: ElsaSpace.space2,
            runSpacing: ElsaSpace.space2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ElsaButton(
                label: a.acceptLabel,
                variant: ElsaButtonVariant.secondary,
                onPressed: a.onAccept,
              ),
              ElsaButton(
                label: a.declineLabel,
                variant: ElsaButtonVariant.text,
                onPressed: a.onDecline,
              ),
            ],
          ),
        ),
      if (status != null)
        Text(status!, style: t.captionBold.copyWith(color: c.textSecondary)),
      if (unread && newLabel != null)
        Text(newLabel!, style: t.caption.copyWith(color: c.textBrand)),
    ];
    return ElsaPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      dimWhenDisabled: false,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: ElsaSpace.space1_5),
              child: Container(
                width: ElsaSpace.space2,
                height: ElsaSpace.space2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: unread ? c.textBrand : null,
                ),
              ),
            ),
            const SizedBox(width: ElsaSpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < lines.length; i++) ...[
                    if (i > 0) const SizedBox(height: ElsaSpace.space1),
                    lines[i],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Deslizar a la izquierda para borrar (propuesto): detrás se ve «Borrar»
/// en `status.danger`.
class ElsaSwipeToDelete extends StatelessWidget {
  const ElsaSwipeToDelete({
    required super.key,
    required this.label,
    required this.onDelete,
    required this.child,
  });

  final String label;
  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Dismissible(
      key: key!,
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
        decoration: BoxDecoration(
          color: c.statusDangerBg,
          borderRadius: ElsaRadius.mdAll,
        ),
        child: Text(
          label,
          style: context.elsaText.bodySmSemibold.copyWith(
            color: c.statusDangerFg,
          ),
        ),
      ),
      child: Semantics(
        customSemanticsActions: {CustomSemanticsAction(label: label): onDelete},
        child: child,
      ),
    );
  }
}

/// Aviso dentro de la app al llegar una notificación con la app abierta
/// (propuesto: no está en Penpot). Como el `Toast` (fondo
/// `bg.surface-raised`, radio 10, padding 12 × 16): Bell 16, título
/// 14/700, cuerpo 14/400 `text.secondary` (2 líneas) y cerrar. Tocarlo
/// abre la notificación.
class ElsaInAppNotice extends StatelessWidget {
  const ElsaInAppNotice({
    super.key,
    required this.title,
    required this.closeLabel,
    this.body,
    this.onTap,
    this.onClose,
  });

  final String title;
  final String? body;
  final String closeLabel;
  final VoidCallback? onTap;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Semantics(
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          color: c.bgSurfaceRaised,
          borderRadius: ElsaRadius.mdAll,
          border: Border.all(color: c.borderDefault),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ElsaPressable(
                onTap: onTap,
                semanticLabel: body == null ? title : '$title. $body',
                borderRadius: ElsaRadius.mdAll,
                builder: (context, _) => Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ElsaSpace.space4,
                    ElsaSpace.space3,
                    0,
                    ElsaSpace.space3,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Icon(
                          ElsaIcons.bell,
                          size: ElsaSize.iconSm,
                          color: c.textBrand,
                        ),
                      ),
                      const SizedBox(width: ElsaSpace.space2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: t.bodySmBold),
                            if (body != null) ...[
                              const SizedBox(height: ElsaSpace.space0_5),
                              Text(
                                body!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: t.bodySm.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ElsaPressable(
              onTap: onClose,
              semanticLabel: closeLabel,
              borderRadius: ElsaRadius.xsAll,
              builder: (context, _) => Padding(
                padding: const EdgeInsets.all(ElsaSpace.space3),
                child: Icon(
                  ElsaIcons.x,
                  size: ElsaSize.iconSm,
                  color: c.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Muestra un [ElsaInAppNotice] arriba durante [duration]. Entra con
/// fundido y bajada (solo fundido si se reduce el movimiento). Uno a la
/// vez: el nuevo reemplaza al anterior.
void showElsaInAppNotice(
  BuildContext context, {
  required String title,
  required String closeLabel,
  String? body,
  VoidCallback? onTap,
  Duration duration = const Duration(seconds: 5),
}) {
  _current?.call();
  final overlay = Overlay.of(context, rootOverlay: true);
  late OverlayEntry entry;
  var removed = false;
  void remove() {
    if (removed) return;
    removed = true;
    entry.remove();
    if (_current == remove) _current = null;
  }

  entry = OverlayEntry(
    builder: (context) => _InAppNoticeHost(
      title: title,
      body: body,
      closeLabel: closeLabel,
      duration: duration,
      onTap: onTap,
      onDismissed: remove,
    ),
  );
  _current = remove;
  overlay.insert(entry);
}

VoidCallback? _current;

class _InAppNoticeHost extends StatefulWidget {
  const _InAppNoticeHost({
    required this.title,
    required this.closeLabel,
    required this.duration,
    required this.onDismissed,
    this.body,
    this.onTap,
  });

  final String title;
  final String? body;
  final String closeLabel;
  final Duration duration;
  final VoidCallback onDismissed;
  final VoidCallback? onTap;

  @override
  State<_InAppNoticeHost> createState() => _InAppNoticeHostState();
}

class _InAppNoticeHostState extends State<_InAppNoticeHost>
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
    final reduce = ElsaMotion.reduce(context);
    _controller.duration = reduce ? ElsaMotion.instant : ElsaMotion.normal;
    final curved = CurvedAnimation(
      parent: _controller,
      curve: ElsaMotion.enter,
      reverseCurve: ElsaMotion.exit,
    );
    Widget notice = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: ElsaInAppNotice(
        title: widget.title,
        body: widget.body,
        closeLabel: widget.closeLabel,
        onClose: _close,
        onTap: widget.onTap == null
            ? null
            : () {
                widget.onTap!();
                _close();
              },
      ),
    );
    notice = FadeTransition(opacity: curved, child: notice);
    if (!reduce) {
      notice = SlideTransition(
        position: Tween(
          begin: const Offset(0, -0.2),
          end: Offset.zero,
        ).animate(curved),
        child: notice,
      );
    }
    return SafeArea(
      child: Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(ElsaSpace.space4),
            child: notice,
          ),
        ),
      ),
    );
  }
}
