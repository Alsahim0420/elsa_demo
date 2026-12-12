import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_button.dart';
import 'elsa_icons.dart';
import 'elsa_logo.dart';

/// Estados de `Componentes / Estados / ScreenState`.
enum ElsaScreenStateKind { empty, error, noPermission, offline, success }

/// `Componentes / Estados / ScreenState`.
///
/// Padding 48 × 16, columna centrada con separación 8: icono 40, título
/// `title.section`, texto 14/400 que dice qué hacer y, si hay [actionLabel],
/// una sola acción `primary` 16 más abajo.
///
/// Iconos por estado: vacío Tray `text.secondary` · error WarningCircle
/// `status.danger.fg` · sin permiso Lock `text.secondary` · sin conexión
/// WifiSlash `status.warning.fg` · éxito CheckCircle `status.success.fg`.
///
/// «Cargando» no va aquí: se usan esqueletos con la forma del contenido.
class ElsaScreenState extends StatelessWidget {
  const ElsaScreenState({
    super.key,
    required this.kind,
    required this.title,
    required this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final ElsaScreenStateKind kind;
  final String title;
  final String message;

  /// Otro icono para el mismo estado (p. ej. UsersThree en FEED-004).
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Segunda acción, botón `text` bajo la principal (p. ej. «VOLVER AL
  /// PERFIL» en ACT-004).
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final (defaultIcon, color) = switch (kind) {
      ElsaScreenStateKind.empty => (ElsaIcons.tray, c.textSecondary),
      ElsaScreenStateKind.error => (ElsaIcons.warningCircle, c.statusDangerFg),
      ElsaScreenStateKind.noPermission => (ElsaIcons.lock, c.textSecondary),
      ElsaScreenStateKind.offline => (ElsaIcons.wifiSlash, c.statusWarningFg),
      ElsaScreenStateKind.success => (ElsaIcons.checkCircle, c.statusSuccessFg),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space4,
        vertical: ElsaSpace.space12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(
              icon ?? defaultIcon,
              size: ElsaSize.iconXl,
              color: color,
            ),
          ),
          const SizedBox(height: ElsaSpace.space2),
          Semantics(
            header: true,
            child: Text(
              title,
              style: t.titleSection,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: ElsaSpace.space2),
          Text(message, style: t.bodySm, textAlign: TextAlign.center),
          if (actionLabel != null) ...[
            const SizedBox(height: ElsaSpace.space2 + ElsaSpace.space4),
            ElsaButton(label: actionLabel!, onPressed: onAction),
          ],
          if (secondaryLabel != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            ElsaButton(
              label: secondaryLabel!,
              onPressed: onSecondary,
              variant: ElsaButtonVariant.text,
            ),
          ],
        ],
      ),
    );
  }
}

/// Bloque de esqueleto: forma final del contenido, brillo de `bg.surface` a
/// `bg.surface-raised` en ciclo de 1,2 s. Con movimiento reducido, fijo.
class ElsaSkeleton extends StatefulWidget {
  const ElsaSkeleton({
    super.key,
    this.width,
    this.height = 14,
    this.borderRadius = ElsaRadius.xsAll,
  });

  final double? width;
  final double height;
  final BorderRadius borderRadius;

  @override
  State<ElsaSkeleton> createState() => _ElsaSkeletonState();
}

class _ElsaSkeletonState extends State<ElsaSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: ElsaMotion.loop,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ElsaMotion.reduce(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final reduce = ElsaMotion.reduce(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: reduce
              ? c.bgSurfaceRaised
              : Color.lerp(c.bgSurface, c.bgSurfaceRaised, _controller.value),
          borderRadius: widget.borderRadius,
        ),
      ),
    );
  }
}

/// `Componentes / Estados / Skeleton` · esqueleto de un ítem de lista.
///
/// Card con padding 12 y separación 16: miniatura 72 radio 4 y dos líneas de
/// 14 (180 y 120) separadas 8.
class ElsaSkeletonListItem extends StatelessWidget {
  const ElsaSkeletonListItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Cargando',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(ElsaSpace.space3),
          decoration: BoxDecoration(
            color: context.elsaColors.bgSurface,
            borderRadius: ElsaRadius.mdAll,
          ),
          child: const Row(
            children: [
              ElsaSkeleton(width: 72, height: 72),
              SizedBox(width: ElsaSpace.space4),
              // Flexible: en teléfonos de 320 no caben los 180.
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ElsaSkeleton(width: 180),
                    SizedBox(height: ElsaSpace.space2),
                    ElsaSkeleton(width: 120),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `Componentes / Estados / Cargando ELSA` · logo (112 × 62) y anillo de
/// carga de 40 (pista `bg.surface-third`, arco verde, trazo 4), separación 24.
/// Solo para el arranque de la app; dentro de pantallas, esqueletos.
class ElsaLoadingElsa extends StatefulWidget {
  const ElsaLoadingElsa({super.key});

  @override
  State<ElsaLoadingElsa> createState() => _ElsaLoadingElsaState();
}

class _ElsaLoadingElsaState extends State<ElsaLoadingElsa>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: ElsaMotion.loop,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final reduce = ElsaMotion.reduce(context);
    return Semantics(
      label: 'Cargando',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ElsaLogo(height: 62.4),
          const SizedBox(height: ElsaSpace.space6),
          SizedBox.square(
            dimension: ElsaSize.iconXl,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _RingPainter(
                  track: c.bgSurfaceThird,
                  arc: c.bgBrand,
                  turn: reduce ? 0 : _controller.value,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.track, required this.arc, required this.turn});

  final Color track;
  final Color arc;
  final double turn;

  static const double _stroke = 4;

  @override
  void paint(Canvas canvas, Size size) {
    // Círculo de 34 dentro de la caja de 40, como en Penpot.
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: 17);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..color = track;
    canvas.drawOval(rect, base);
    canvas.drawArc(
      rect,
      -math.pi / 2 + turn * 2 * math.pi,
      math.pi / 2,
      false,
      base
        ..color = arc
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.turn != turn || old.track != track || old.arc != arc;
}
