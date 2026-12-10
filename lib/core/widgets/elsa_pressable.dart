import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Base interactiva de todos los componentes (sección 06 · estados):
///
/// * hover y presionado se reportan en `states` para que cada componente
///   cambie su color (superficie → `bg.surface-raised`, primario → hover/pressed);
/// * foco visible: anillo de 2 px `color.focus` separado 2 px, sin mover el layout;
/// * deshabilitado: opacidad 0,6 y sin eventos.
class ElsaPressable extends StatefulWidget {
  const ElsaPressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.borderRadius = ElsaRadius.mdAll,
    this.semanticLabel,
    this.isButton = true,
    this.selected,
    this.toggled,
    this.focusNode,
    this.autofocus = false,
    this.dimWhenDisabled = true,
    this.mouseCursor,
  });

  /// `null` deshabilita el componente.
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, Set<WidgetState> states) builder;

  /// Radio del anillo de foco (el del componente).
  final BorderRadius borderRadius;
  final String? semanticLabel;
  final bool isButton;
  final bool? selected;
  final bool? toggled;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool dimWhenDisabled;
  final MouseCursor? mouseCursor;

  @override
  State<ElsaPressable> createState() => _ElsaPressableState();
}

class _ElsaPressableState extends State<ElsaPressable> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focusVisible = false;

  bool get _enabled => widget.onTap != null;

  Set<WidgetState> get _states => {
    if (!_enabled) WidgetState.disabled,
    if (_enabled && _hovered) WidgetState.hovered,
    if (_enabled && _pressed) WidgetState.pressed,
    if (_enabled && _focusVisible) WidgetState.focused,
    if (widget.selected ?? false) WidgetState.selected,
  };

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.elsaColors;
    final states = _states;

    Widget child = widget.builder(context, states);

    if (states.contains(WidgetState.focused)) {
      child = CustomPaint(
        foregroundPainter: _FocusRingPainter(
          color: colors.focus,
          borderRadius: widget.borderRadius,
        ),
        child: child,
      );
    }

    child = FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: _enabled
          ? (widget.mouseCursor ?? SystemMouseCursors.click)
          : SystemMouseCursors.basic,
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focusVisible = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap?.call();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: child,
      ),
    );

    if (!_enabled && widget.dimWhenDisabled) {
      child = Opacity(opacity: ElsaOpacity.disabled, child: child);
    }

    return Semantics(
      button: widget.isButton,
      enabled: _enabled,
      selected: widget.selected,
      toggled: widget.toggled,
      label: widget.semanticLabel,
      child: child,
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  _FocusRingPainter({required this.color, required this.borderRadius});

  final Color color;
  final BorderRadius borderRadius;

  // Separación 2 px + mitad del trazo de 2 px.
  static const double _inflate = 2 + ElsaBorderWidth.focus / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = borderRadius
        .resolve(TextDirection.ltr)
        .toRRect(Offset.zero & size)
        .inflate(_inflate);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ElsaBorderWidth.focus
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter old) =>
      old.color != color || old.borderRadius != borderRadius;
}
