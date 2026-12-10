import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Serie de [ElsaLineChart].
class ElsaLineSeries {
  const ElsaLineSeries({
    required this.label,
    required this.values,
    required this.color,
    this.secondary = false,
  });

  final String label;
  final List<double> values;
  final Color color;

  /// Va en su propia escala, con las etiquetas a la derecha (p. ej. ACWR
  /// junto a Fitness y Fatiga).
  final bool secondary;
}

/// Gráfica de líneas (propuesta: Penpot no tiene una; sigue las reglas de
/// `ChartCard`).
///
/// 200 de alto sobre `data.bg`, radio 10. Grid de 1 px `data.grid` con 4
/// líneas; etiquetas de ejes en caption `data.axis`. Líneas de 2 px
/// redondeadas; [zeroLine] dibuja el 0 discontinuo en `data.reference`. Se
/// dibujan de izquierda a derecha en 600 ms (sin animación si se reduce
/// movimiento). Debajo, la leyenda con un punto de 8 por serie. Accesible
/// con [semanticLabel] (resumen en texto).
class ElsaLineChart extends StatelessWidget {
  const ElsaLineChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.firstLabel,
    this.lastLabel,
    this.zeroLine = false,
    this.showLegend = true,
  });

  final List<ElsaLineSeries> series;
  final String semanticLabel;

  /// Etiquetas del eje X bajo el primer y el último punto.
  final String? firstLabel;
  final String? lastLabel;
  final bool zeroLine;
  final bool showLegend;

  static const double height = 200;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final reduce = ElsaMotion.reduce(context);
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: height,
              decoration: BoxDecoration(
                color: c.dataBg,
                borderRadius: ElsaRadius.mdAll,
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reduce ? 1 : 0, end: 1),
                duration: reduce ? Duration.zero : ElsaMotion.chart,
                curve: ElsaMotion.standard,
                builder: (context, progress, _) => CustomPaint(
                  size: Size.infinite,
                  painter: _LinePainter(
                    series: series,
                    progress: progress,
                    colors: c,
                    axisStyle: t.caption.copyWith(color: c.dataAxis),
                    firstLabel: firstLabel,
                    lastLabel: lastLabel,
                    zeroLine: zeroLine,
                    textDirection: Directionality.of(context),
                  ),
                ),
              ),
            ),
            if (showLegend) ...[
              const SizedBox(height: ElsaSpace.space3),
              Wrap(
                spacing: ElsaSpace.space4,
                runSpacing: ElsaSpace.space1,
                children: [
                  for (final s in series)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: ElsaSpace.space2,
                          height: ElsaSpace.space2,
                          decoration: BoxDecoration(
                            color: s.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: ElsaSpace.space1_5),
                        Text(
                          s.label,
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Range {
  _Range(Iterable<double> values, {required bool includeZero}) {
    var lo = double.infinity, hi = -double.infinity;
    for (final v in values) {
      lo = math.min(lo, v);
      hi = math.max(hi, v);
    }
    if (lo == double.infinity) lo = hi = 0;
    if (includeZero) {
      lo = math.min(lo, 0);
      hi = math.max(hi, 0);
    }
    if (hi - lo < 1e-6) hi = lo + 1;
    final pad = (hi - lo) * 0.1;
    min = lo - pad;
    max = hi + pad;
  }

  late final double min;
  late final double max;

  double fraction(double v) => (v - min) / (max - min);
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.series,
    required this.progress,
    required this.colors,
    required this.axisStyle,
    required this.firstLabel,
    required this.lastLabel,
    required this.zeroLine,
    required this.textDirection,
  });

  final List<ElsaLineSeries> series;
  final double progress;
  final ElsaColors colors;
  final TextStyle axisStyle;
  final String? firstLabel;
  final String? lastLabel;
  final bool zeroLine;
  final TextDirection textDirection;

  static const double _padding = 12;
  static const double _axisWidth = 28;
  static const double _bottom = 22;
  static const int _ticks = 4;

  TextPainter _text(String s) => TextPainter(
    text: TextSpan(text: s, style: axisStyle),
    textDirection: textDirection,
  )..layout();

  static String _format(double v, double span) =>
      span < 5 ? v.toStringAsFixed(1) : v.round().toString();

  @override
  void paint(Canvas canvas, Size size) {
    final primary = [
      for (final s in series)
        if (!s.secondary) ...s.values,
    ];
    final secondaryValues = [
      for (final s in series)
        if (s.secondary) ...s.values,
    ];
    final left = _Range(primary, includeZero: zeroLine);
    final right = secondaryValues.isEmpty
        ? null
        : _Range(secondaryValues, includeZero: false);

    final plotLeft = _padding + _axisWidth;
    final plotRight = size.width - _padding - (right == null ? 0 : _axisWidth);
    const plotTop = _padding;
    final plotBottom = size.height - _bottom;
    final plotHeight = plotBottom - plotTop;
    final plotWidth = math.max(1.0, plotRight - plotLeft);

    final grid = Paint()
      ..color = colors.dataGrid
      ..strokeWidth = ElsaBorderWidth.defaultWidth;
    for (var i = 0; i < _ticks; i++) {
      final f = i / (_ticks - 1);
      final y = plotBottom - f * plotHeight;
      canvas.drawLine(Offset(plotLeft, y), Offset(plotRight, y), grid);
      final l = _text(
        _format(left.min + f * (left.max - left.min), left.max - left.min),
      );
      l.paint(canvas, Offset(_padding, y - l.height / 2));
      if (right != null) {
        final r = _text(
          _format(
            right.min + f * (right.max - right.min),
            right.max - right.min,
          ),
        );
        r.paint(canvas, Offset(plotRight + 4, y - r.height / 2));
      }
    }

    if (zeroLine && left.min < 0 && left.max > 0) {
      final y = plotBottom - left.fraction(0) * plotHeight;
      final paint = Paint()
        ..color = colors.dataReference
        ..strokeWidth = ElsaBorderWidth.defaultWidth;
      for (var x = plotLeft; x < plotRight; x += 8) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 4, plotRight), y),
          paint,
        );
      }
    }

    // Recorta para dibujar las líneas de izquierda a derecha.
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
        plotLeft - 2,
        0,
        plotLeft + plotWidth * progress + 2,
        size.height,
      ),
    );
    for (final s in series) {
      final n = s.values.length;
      if (n == 0) continue;
      final range = s.secondary && right != null ? right : left;
      final path = ui.Path();
      for (var i = 0; i < n; i++) {
        final x = n == 1 ? plotLeft : plotLeft + plotWidth * i / (n - 1);
        final y = plotBottom - range.fraction(s.values[i]) * plotHeight;
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = s.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.restore();

    final labelY = plotBottom + 4;
    if (firstLabel != null) {
      _text(firstLabel!).paint(canvas, Offset(plotLeft, labelY));
    }
    if (lastLabel != null) {
      final p = _text(lastLabel!);
      p.paint(canvas, Offset(plotRight - p.width, labelY));
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.progress != progress ||
      old.series != series ||
      old.colors != colors ||
      old.firstLabel != firstLabel ||
      old.lastLabel != lastLabel;
}
