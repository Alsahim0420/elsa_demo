import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_chip.dart';

/// Fila de chips que cambia de sección (Entreno: Hoy · Semana · Histórico…).
///
/// Chips [ElsaChip] con separación 8 en una fila que se desplaza a los lados
/// si no cabe; padding lateral 16 para alinear con el contenido.
class ElsaChipTabs<T> extends StatelessWidget {
  const ElsaChipTabs({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.semanticLabel,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Nombre del grupo para lectores de pantalla («Secciones de Entreno»).
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    container: true,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
      child: Row(
        children: [
          for (final e in options.entries) ...[
            if (e.key != options.keys.first)
              const SizedBox(width: ElsaSpace.space2),
            ElsaChip(
              label: e.value,
              selected: e.key == selected,
              onSelected: (_) => onChanged(e.key),
            ),
          ],
        ],
      ),
    ),
  );
}
