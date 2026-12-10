import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Día de [ElsaTrackColumns].
class ElsaTrackDay {
  const ElsaTrackDay({
    required this.label,
    this.done = 0,
    this.planned = 0,
    this.missed = 0,
    this.highlighted = false,
  });

  /// «L», «M»…
  final String label;
  final double done;
  final double planned;
  final double missed;

  /// Hoy: la letra va en `text.brand`.
  final bool highlighted;
}

/// `Columnas con pista (SD 11.18) · Lun a Dom`.
///
/// Siete columnas de 20 de ancho sobre su pista `data.track` (radio 4
/// arriba), repartidas a lo ancho en 140 de alto. Se apilan de abajo
/// arriba: realizado (`data.primary`), planificado (`status.info.fg`) y no
/// realizado (`data.reference`). Letra del día en caption debajo. Leyenda
/// con un punto de 8 por color. Crecen en 600 ms (sin animación si se
/// reduce movimiento). Accesible con [semanticLabel] (resumen en texto).
class ElsaTrackColumns extends StatelessWidget {
  const ElsaTrackColumns({
    super.key,
    required this.days,
    required this.doneLabel,
    required this.plannedLabel,
    required this.missedLabel,
    required this.semanticLabel,
    this.maxValue,
  });

  final List<ElsaTrackDay> days;
  final String doneLabel;
  final String plannedLabel;
  final String missedLabel;
  final String semanticLabel;

  /// Tope de las columnas. Por defecto, el día más cargado.
  final double? maxValue;

  static const double height = 140;
  static const double columnWidth = 20;

  double get _max {
    if (maxValue != null && maxValue! > 0) return maxValue!;
    final m = days.fold<double>(
      0,
      (m, d) => math.max(m, d.done + d.planned + d.missed),
    );
    return m <= 0 ? 1 : m;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final reduce = ElsaMotion.reduce(context);
    final max = _max;

    Widget legend(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: ElsaSpace.space2,
          height: ElsaSpace.space2,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: ElsaSpace.space1_5),
        Text(label, style: t.caption.copyWith(color: c.textSecondary)),
      ],
    );

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: reduce ? 1 : 0, end: 1),
              duration: reduce ? Duration.zero : ElsaMotion.chart,
              curve: ElsaMotion.standard,
              builder: (context, progress, _) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final d in days)
                    Column(
                      children: [
                        _Column(
                          day: d,
                          max: max,
                          progress: progress,
                          colors: c,
                        ),
                        const SizedBox(height: ElsaSpace.space1_5),
                        Text(
                          d.label,
                          style: t.caption.copyWith(
                            color: d.highlighted
                                ? c.textBrand
                                : c.textSecondary,
                            fontWeight: d.highlighted
                                ? ElsaFontWeight.bold
                                : null,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: ElsaSpace.space3),
            Wrap(
              spacing: ElsaSpace.space4,
              runSpacing: ElsaSpace.space1,
              children: [
                legend(c.dataPrimary, doneLabel),
                legend(c.statusInfoFg, plannedLabel),
                legend(c.dataReference, missedLabel),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({
    required this.day,
    required this.max,
    required this.progress,
    required this.colors,
  });

  final ElsaTrackDay day;
  final double max;
  final double progress;
  final ElsaColors colors;

  @override
  Widget build(BuildContext context) {
    double h(double v) =>
        (v / max).clamp(0.0, 1.0) * ElsaTrackColumns.height * progress;
    const top = Radius.circular(ElsaRadius.xs);
    final segments = [
      (day.missed, colors.dataReference),
      (day.planned, colors.statusInfoFg),
      (day.done, colors.dataPrimary),
    ].where((s) => s.$1 > 0).toList();
    return ClipRRect(
      borderRadius: const BorderRadius.only(topLeft: top, topRight: top),
      child: Container(
        width: ElsaTrackColumns.columnWidth,
        height: ElsaTrackColumns.height,
        color: colors.dataTrack,
        alignment: Alignment.bottomCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (v, color) in segments)
              Container(height: h(v), color: color),
          ],
        ),
      ),
    );
  }
}
