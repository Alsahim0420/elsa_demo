import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_badge.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';

/// «Ritmo y señal» (RET-013): «Necesitas 1 cada 9 días» en 14/400
/// `text.secondary` y, al final, la señal. Con letra grande baja de línea.
class ElsaPaceLine extends StatelessWidget {
  const ElsaPaceLine({super.key, required this.text, this.signal});

  final String text;

  /// «alcanzable»; `null` si la meta es muy exigente (se avisa aparte).
  final String? signal;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: ElsaSpace.space2,
    runSpacing: ElsaSpace.space2,
    children: [
      Text(
        text,
        style: context.elsaText.bodySm.copyWith(
          color: context.elsaColors.textSecondary,
        ),
      ),
      if (signal != null) ElsaBadge(label: signal!, status: ElsaStatus.success),
    ],
  );
}

/// «Participando» (RET-013): recuadro de 48 con borde `border.default` y el
/// texto 14/600 centrado. No es un botón.
class ElsaStatusBox extends StatelessWidget {
  const ElsaStatusBox({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: ElsaSize.controlLg),
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(
      horizontal: ElsaSpace.space4,
      vertical: ElsaSpace.space2,
    ),
    decoration: BoxDecoration(
      borderRadius: ElsaRadius.mdAll,
      border: Border.all(color: context.elsaColors.borderDefault),
    ),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: context.elsaText.bodySmSemibold,
    ),
  );
}

/// Fila del ranking (RET-009): puesto, nombre y lo acumulado.
///
/// Mínimo 40 de alto, separadas 2 y el grupo con radio 10 ([first],
/// [last]). Puesto y nombre 14/500 `text.secondary`; valor 14/500
/// `text.brand` y CaretRight. La fila propia va sobre `bg.selected`.
class ElsaRankingRow extends StatelessWidget {
  const ElsaRankingRow({
    super.key,
    required this.position,
    required this.name,
    required this.value,
    this.mine = false,
    this.first = false,
    this.last = false,
    this.onTap,
  });

  final int position;
  final String name;
  final String value;
  final bool mine;
  final bool first;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final radius = BorderRadius.vertical(
      top: first ? const Radius.circular(ElsaRadius.md) : Radius.zero,
      bottom: last ? const Radius.circular(ElsaRadius.md) : Radius.zero,
    );
    final text = t.bodySmMedium.copyWith(
      color: mine ? c.textPrimary : c.textSecondary,
    );
    return ElsaPressable(
      onTap: onTap,
      dimWhenDisabled: false,
      borderRadius: radius,
      semanticLabel: '$position. $name, $value',
      builder: (context, states) => AnimatedContainer(
        duration: ElsaMotion.instant,
        constraints: const BoxConstraints(minHeight: ElsaSize.controlMd),
        padding: const EdgeInsets.symmetric(
          horizontal: ElsaSpace.space3,
          vertical: ElsaSpace.space2,
        ),
        decoration: BoxDecoration(
          color: mine
              ? c.bgSelected
              : states.contains(WidgetState.pressed) ||
                    states.contains(WidgetState.hovered)
              ? c.bgSurfaceRaised
              : c.bgSurface,
          borderRadius: radius,
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: ElsaSize.iconMd),
                child: Text('$position', style: text),
              ),
              const SizedBox(width: ElsaSpace.space2),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text,
                ),
              ),
              const SizedBox(width: ElsaSpace.space2),
              Text(value, style: t.bodySmMedium.copyWith(color: c.textBrand)),
              if (onTap != null) ...[
                const SizedBox(width: ElsaSpace.space2),
                Icon(
                  ElsaIcons.caretRight,
                  size: ElsaSize.iconSm,
                  color: c.textBrand,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Celebración de una meta (propuesta: no está en Penpot). El anillo se
/// completa, aparece el trofeo y salen destellos una sola vez. Si se reduce
/// el movimiento, se ve directamente el final, quieto.
class ElsaCelebration extends StatefulWidget {
  const ElsaCelebration({super.key, required this.semanticLabel});

  final String semanticLabel;

  static const double size = 160;

  @override
  State<ElsaCelebration> createState() => _ElsaCelebrationState();
}

class _ElsaCelebrationState extends State<ElsaCelebration>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: ElsaMotion.loop,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ElsaMotion.reduce(context)) {
      _controller.value = 1;
    } else if (!_controller.isCompleted) {
      _controller.forward();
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
    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: SizedBox.square(
        dimension: ElsaCelebration.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final v = _controller.value;
            double part(double from, double to) => ElsaMotion.enter.transform(
              ((v - from) / (to - from)).clamp(0, 1),
            );
            return CustomPaint(
              painter: _CelebrationPainter(
                ring: part(0, 0.5),
                burst: part(0.4, 1),
                track: c.bgSurfaceThird,
                colors: [
                  c.bgBrand,
                  c.dataHeartRate,
                  c.dataPower,
                  c.textPrimary,
                ],
              ),
              child: Center(
                child: Transform.scale(
                  scale: part(0.3, 0.7),
                  child: Icon(
                    ElsaIcons.trophy,
                    size: ElsaSize.controlLg,
                    color: c.textBrand,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CelebrationPainter extends CustomPainter {
  const _CelebrationPainter({
    required this.ring,
    required this.burst,
    required this.track,
    required this.colors,
  });

  final double ring;
  final double burst;
  final Color track;

  /// El primero es el del anillo.
  final List<Color> colors;

  static const _sparks = 16;
  static const double _stroke = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.32;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _stroke;
    canvas
      ..drawCircle(center, radius, line..color = track)
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        math.pi * 2 * ring,
        false,
        line..color = colors.first,
      );
    if (burst <= 0) return;
    final dot = Paint();
    for (var i = 0; i < _sparks; i++) {
      final angle = math.pi * 2 * i / _sparks;
      final reach =
          radius + _stroke + (size.width * (0.1 + 0.04 * (i % 2))) * burst;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * reach,
        i.isEven ? 3 : 2,
        dot..color = colors[i % colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(_CelebrationPainter old) =>
      old.ring != ring || old.burst != burst || old.track != track;
}
