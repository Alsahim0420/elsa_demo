import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';

/// Tono del valor de una métrica: el color del estado.
enum ElsaMetricTone { neutral, brand, warning, danger }

/// `Componentes / Métrica / Metric · bloque`.
///
/// `label.medium` + valor `body.sm.semibold` (separación 4). El valor toma el
/// color del estado: `text.primary`, `text.brand`, `status.warning-value` o
/// `status.danger.fg`. Con [onInfo] aparece el icono Info 16
/// `text.secondary` junto al label.
class ElsaMetric extends StatelessWidget {
  const ElsaMetric({
    super.key,
    required this.label,
    required this.value,
    this.tone = ElsaMetricTone.neutral,
    this.onInfo,
  });

  final String label;
  final String value;
  final ElsaMetricTone tone;
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final valueColor = switch (tone) {
      ElsaMetricTone.neutral => c.textPrimary,
      ElsaMetricTone.brand => c.textBrand,
      ElsaMetricTone.warning => c.statusWarningValue,
      ElsaMetricTone.danger => c.statusDangerFg,
    };

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Textos largos o columnas estrechas: el label baja de línea.
              Flexible(child: Text(label, style: t.labelMedium)),
              if (onInfo != null) ...[
                const SizedBox(width: ElsaSpace.space1),
                ElsaPressable(
                  onTap: onInfo,
                  semanticLabel: 'Más información sobre $label',
                  borderRadius: ElsaRadius.fullAll,
                  builder: (context, _) => Icon(
                    ElsaIcons.info,
                    size: ElsaSize.iconSm,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: ElsaSpace.space1),
          Text(value, style: t.bodySmSemibold.copyWith(color: valueColor)),
        ],
      ),
    );
  }
}

/// `Componentes / Métrica / Metric` · grupo de métricas en fila, separación 16.
class ElsaMetricGroup extends StatelessWidget {
  const ElsaMetricGroup({super.key, required this.metrics});

  final List<ElsaMetric> metrics;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: ElsaSpace.space4,
      runSpacing: ElsaSpace.space4,
      children: metrics,
    );
  }
}
