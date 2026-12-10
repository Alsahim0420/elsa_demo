import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Escala de estado del día (Rendimiento · «Estado del día»).
///
/// Tramos de 6 de alto con separación 4 y radio full: el actual en
/// `bg.brand`, los demás en `data.track`. Debajo, el primer y el último
/// nombre en caption `text.secondary` («Recuperando» … «Entrenando
/// fuerte»). Se lee como «Estado: Óptimo, 2 de 4».
class ElsaReadinessScale extends StatelessWidget {
  const ElsaReadinessScale({
    super.key,
    required this.labels,
    required this.index,
    this.semanticPrefix = 'Estado',
  });

  /// Nombre de cada tramo, de menos a más carga.
  final List<String> labels;
  final int index;
  final String semanticPrefix;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final caption = context.elsaText.caption.copyWith(color: c.textSecondary);
    return Semantics(
      label:
          '$semanticPrefix: ${labels[index]}, ${index + 1} de ${labels.length}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                for (var i = 0; i < labels.length; i++) ...[
                  if (i > 0) const SizedBox(width: ElsaSpace.space1),
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == index ? c.bgBrand : c.dataTrack,
                        borderRadius: ElsaRadius.fullAll,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: ElsaSpace.space1_5),
            Row(
              children: [
                Expanded(child: Text(labels.first, style: caption)),
                const SizedBox(width: ElsaSpace.space2),
                Flexible(
                  child: Text(
                    labels.last,
                    style: caption,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
