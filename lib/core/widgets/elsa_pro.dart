import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_card.dart';
import 'elsa_progress.dart';

/// Fila de [ElsaTierComparison]: una función y lo que trae cada plan.
class ElsaTierRow {
  const ElsaTierRow({
    required this.title,
    required this.free,
    required this.pro,
    this.freeNote,
  });

  final String title;
  final String free;
  final String pro;

  /// Etiqueta sobre lo de Freemium («Durante 2 meses desde tu registro»).
  final String? freeNote;
}

/// Comparación Freemium y Pro por función (PAG-002, propuesto como
/// componente). Card (padding 8 × 12) con título 16/600; cada fila tiene el
/// nombre 14/600 y dos columnas: Freemium `text.secondary` y Pro
/// `text.brand`, 14/400, con su etiqueta `label.caps`. Filas separadas 16.
class ElsaTierComparison extends StatelessWidget {
  const ElsaTierComparison({
    super.key,
    required this.freeLabel,
    required this.proLabel,
    required this.rows,
    this.title,
  });

  final String? title;
  final String freeLabel;
  final String proLabel;
  final List<ElsaTierRow> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    Widget column(String label, String text, Color color, {String? note}) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: t.labelCaps.copyWith(color: c.textSecondary),
            ),
            if (note != null) ...[
              const SizedBox(height: ElsaSpace.space1),
              Text(note, style: t.label.copyWith(color: c.textSecondary)),
            ],
            const SizedBox(height: ElsaSpace.space1),
            Text(text, style: t.bodySm.copyWith(color: color)),
          ],
        );
    return ElsaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space3,
        vertical: ElsaSpace.space2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Semantics(header: true, child: Text(title!, style: t.titleMd)),
            const SizedBox(height: ElsaSpace.space3),
          ],
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: ElsaSpace.space4),
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(rows[i].title, style: t.bodySmSemibold),
                  const SizedBox(height: ElsaSpace.space2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: column(
                          freeLabel,
                          rows[i].free,
                          c.textSecondary,
                          note: rows[i].freeNote,
                        ),
                      ),
                      const SizedBox(width: ElsaSpace.space3),
                      Expanded(
                        child: column(proLabel, rows[i].pro, c.textBrand),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Planes en cuadrícula de 2 columnas (PAG-007 · Elige tu plan): una
/// [ElsaPlanCard] por plan, separadas 8.
class ElsaPlanGrid extends StatelessWidget {
  const ElsaPlanGrid({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
    this.semanticLabel = 'Planes',
  });

  final List<ElsaPlanOption> options;
  final int selectedIndex;

  /// `null` deshabilita la elección (p. ej. mientras se paga).
  final ValueChanged<int>? onSelected;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final rows = <List<int>>[
      for (var i = 0; i < options.length; i += 2)
        [i, if (i + 1 < options.length) i + 1],
    ];
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Column(
        children: [
          for (final row in rows) ...[
            if (row != rows.first) const SizedBox(height: ElsaSpace.space2),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final i in row) ...[
                    if (i != row.first) const SizedBox(width: ElsaSpace.space2),
                    Expanded(
                      child: ElsaPlanCard(
                        name: options[i].name,
                        price: options[i].price,
                        detail: options[i].detail,
                        selected: i == selectedIndex,
                        onTap: onSelected == null ? null : () => onSelected!(i),
                      ),
                    ),
                  ],
                  if (row.length == 1) ...[
                    const SizedBox(width: ElsaSpace.space2),
                    const Expanded(child: SizedBox()),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
