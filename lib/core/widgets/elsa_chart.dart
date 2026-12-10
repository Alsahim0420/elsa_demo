import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// `Componentes / Datos / ChartCard` · gráfica de columnas.
///
/// Sección `bg.surface` (padding 16, radio 10) con la gráfica de 240 de alto
/// sobre `data.bg`, radio 10. Título 16/600. Ejes en caption (11) y grid de
/// 1 px `data.grid`. Columnas de 20 con separación 4 y radio 4 arriba, con la
/// pista `data.track` detrás; relleno `data.primary` del 100 % al 40 %
/// (`opacity.data-fill`); las caídas en `data.drop`. Referencia: línea de
/// 1 px discontinua `data.reference`. Las barras crecen desde la base en
/// 600 ms (sin animación si se reduce movimiento).
///
/// Accesibilidad: lleva un resumen en texto (mínimo, máximo y promedio).
class ElsaChartCard extends StatelessWidget {
  const ElsaChartCard({
    super.key,
    required this.title,
    required this.values,
    this.maxValue,
    this.yTicks = 5,
    this.firstLabel,
    this.lastLabel,
    this.reference,
    this.referenceLabel,
    this.dropIndexes = const {},
    this.unit = '',
  });

  final String title;
  final List<double> values;

  /// Tope del eje Y. Por defecto, el máximo redondeado hacia arriba.
  final double? maxValue;

  /// Número de líneas del grid (incluye el 0).
  final int yTicks;

  /// Etiquetas del eje X bajo la primera y la última columna («T1», «T9»).
  final String? firstLabel;
  final String? lastLabel;

  /// Valor de la línea de referencia (p. ej. el promedio).
  final double? reference;

  /// Texto de la referencia («Prom. 240 W»).
  final String? referenceLabel;

  /// Columnas que se dibujan como caída (`data.drop`).
  final Set<int> dropIndexes;

  /// Unidad para el resumen accesible («W», «km»…).
  final String unit;

  static const double chartHeight = 240;

  double get _max {
    if (maxValue != null) return maxValue!;
    final m = values.fold<double>(0, math.max);
    if (m <= 0) return 1;
    final step = math.pow(10, (math.log(m) / math.ln10).floor()).toDouble();
    return (m / step).ceil() * step;
  }

  String _summary() {
    if (values.isEmpty) return '$title: sin datos';
    final min = values.reduce(math.min);
    final max = values.reduce(math.max);
    final avg = values.reduce((a, b) => a + b) / values.length;
    String f(double v) => '${v.round()}${unit.isEmpty ? '' : ' $unit'}';
    return '$title. Mínimo ${f(min)}, máximo ${f(max)}, promedio ${f(avg)}.';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final reduce = ElsaMotion.reduce(context);

    return Container(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: ElsaRadius.mdAll,
      ),
      child: Semantics(
        label: _summary(),
        child: ExcludeSemantics(
          child: Container(
            height: chartHeight,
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
                painter: _ColumnChartPainter(
                  title: title,
                  values: values,
                  max: _max,
                  yTicks: yTicks,
                  firstLabel: firstLabel,
                  lastLabel: lastLabel,
                  reference: reference,
                  referenceLabel: referenceLabel,
                  dropIndexes: dropIndexes,
                  progress: progress,
                  colors: c,
                  titleStyle: t.titleMd,
                  axisStyle: t.caption.copyWith(color: c.dataAxis),
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColumnChartPainter extends CustomPainter {
  _ColumnChartPainter({
    required this.title,
    required this.values,
    required this.max,
    required this.yTicks,
    required this.firstLabel,
    required this.lastLabel,
    required this.reference,
    required this.referenceLabel,
    required this.dropIndexes,
    required this.progress,
    required this.colors,
    required this.titleStyle,
    required this.axisStyle,
    required this.textDirection,
  });

  final String title;
  final List<double> values;
  final double max;
  final int yTicks;
  final String? firstLabel;
  final String? lastLabel;
  final double? reference;
  final String? referenceLabel;
  final Set<int> dropIndexes;
  final double progress;
  final ElsaColors colors;
  final TextStyle titleStyle;
  final TextStyle axisStyle;
  final TextDirection textDirection;

  // Geometría de Penpot (gráfica de 284 × 240).
  static const double _padding = 12;
  static const double _axisLabelX = 8;
  static const double _plotLeft = 36;
  static const double _plotTop = 54;
  static const double _plotBottomInset = 26;
  static const double _columnWidth = 20;
  static const double _columnGap = 4;
  static const double _xLabelGap = 6;

  TextPainter _text(String s, TextStyle style) => TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: textDirection,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final plotRight = size.width - _padding;
    final plotBottom = size.height - _plotBottomInset;
    final plotHeight = plotBottom - _plotTop;
    final plotWidth = plotRight - _plotLeft;

    // Título.
    _text(title, titleStyle).paint(canvas, const Offset(_padding, _padding));

    // Grid y etiquetas del eje Y (de 0 abajo a max arriba).
    final gridPaint = Paint()
      ..color = colors.dataGrid
      ..strokeWidth = ElsaBorderWidth.defaultWidth;
    for (var i = 0; i < yTicks; i++) {
      final f = yTicks == 1 ? 0.0 : i / (yTicks - 1);
      final y = plotBottom - f * plotHeight;
      canvas.drawLine(Offset(_plotLeft, y), Offset(plotRight, y), gridPaint);
      final label = _text(_format(max * f), axisStyle);
      label.paint(canvas, Offset(_axisLabelX, y - label.height / 2));
    }

    // Columnas centradas en el área: 20 de ancho, separación 4.
    final n = values.length;
    if (n > 0) {
      final step = _columnWidth + _columnGap;
      final total = n * _columnWidth + (n - 1) * _columnGap;
      final startX = _plotLeft + math.max(0, (plotWidth - total) / 2);
      const top = Radius.circular(ElsaRadius.xs);

      for (var i = 0; i < n; i++) {
        final x = startX + i * step;
        final track = RRect.fromRectAndCorners(
          Rect.fromLTWH(x, _plotTop, _columnWidth, plotHeight),
          topLeft: top,
          topRight: top,
        );
        canvas.drawRRect(track, Paint()..color = colors.dataTrack);

        final h = (values[i].clamp(0, max) / max) * plotHeight * progress;
        if (h <= 0) continue;
        final rect = Rect.fromLTWH(x, plotBottom - h, _columnWidth, h);
        final color = dropIndexes.contains(i)
            ? colors.dataDrop
            : colors.dataPrimary;
        final paint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color,
              color.withValues(alpha: ElsaOpacity.dataFill),
            ],
          ).createShader(rect);
        canvas.drawRRect(
          RRect.fromRectAndCorners(rect, topLeft: top, topRight: top),
          paint,
        );
      }

      // Etiquetas X bajo la primera y la última columna.
      final labelY = plotBottom + _xLabelGap;
      if (firstLabel != null) {
        final p = _text(firstLabel!, axisStyle);
        p.paint(canvas, Offset(startX + (_columnWidth - p.width) / 2, labelY));
      }
      if (lastLabel != null && n > 1) {
        final p = _text(lastLabel!, axisStyle);
        final x = startX + (n - 1) * step;
        p.paint(canvas, Offset(x + (_columnWidth - p.width) / 2, labelY));
      }
    }

    // Línea de referencia discontinua.
    if (reference != null) {
      final y = plotBottom - (reference!.clamp(0, max) / max) * plotHeight;
      final paint = Paint()
        ..color = colors.dataReference
        ..strokeWidth = ElsaBorderWidth.defaultWidth;
      const dash = 4.0;
      for (var x = _plotLeft; x < plotRight; x += dash * 2) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + dash, plotRight), y),
          paint,
        );
      }
      if (referenceLabel != null) {
        final p = _text(
          referenceLabel!,
          axisStyle.copyWith(color: colors.dataReference),
        );
        p.paint(
          canvas,
          Offset(plotRight - p.width - 2, _plotTop - p.height - 4),
        );
      }
    }
  }

  static String _format(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  bool shouldRepaint(_ColumnChartPainter old) =>
      old.progress != progress ||
      old.values != values ||
      old.max != max ||
      old.colors != colors ||
      old.reference != reference ||
      old.title != title;
}

/// Día de [ElsaWeekTracker].
class ElsaWeekDay {
  const ElsaWeekDay({required this.label, required this.value});

  /// «Lun», «Mar»…
  final String label;

  /// «1h», «0», «1,5»…
  final String value;
}

/// `Componentes / Datos / WeekTracker` (seguimiento semanal, ancho completo).
///
/// Fondo `bg.surface`, padding 12 × 16, separación 16. Cabecera:
/// `title.section` + total en `metric.lg` verde. Siete días flex 1
/// (separación 12): día 11/500 `text.secondary` y valor 16/500, separación 8.
class ElsaWeekTracker extends StatelessWidget {
  const ElsaWeekTracker({
    super.key,
    required this.days,
    required this.total,
    this.title = 'Tu semana',
  });

  final String title;
  final String total;
  final List<ElsaWeekDay> days;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Container(
      width: double.infinity,
      color: c.bgSurface,
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space4,
        vertical: ElsaSpace.space3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: t.titleSection),
                ),
              ),
              Text(total, style: t.metricLg.copyWith(color: c.textBrand)),
            ],
          ),
          const SizedBox(height: ElsaSpace.space4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < days.length; i++) ...[
                if (i > 0) const SizedBox(width: ElsaSpace.space3),
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      children: [
                        Text(
                          days[i].label,
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                        const SizedBox(height: ElsaSpace.space2),
                        Text(
                          days[i].value,
                          style: t.bodyMd.copyWith(
                            fontWeight: ElsaFontWeight.medium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
