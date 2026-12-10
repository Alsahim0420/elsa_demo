import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// `Componentes / Badge / Badge` (success, warning, danger, info).
///
/// Alto 32, padding 8 × 12, radio 10, texto 14/500, ancho mínimo 60.
/// Fondo `status.<estado>.bg`, texto `status.<estado>.fg`.
/// El estado nunca depende solo del color: el texto debe decirlo («Óptimo»,
/// «Atención», «Exceso»…).
class ElsaBadge extends StatelessWidget {
  const ElsaBadge({super.key, required this.label, required this.status});

  final String label;
  final ElsaStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Container(
      height: ElsaSize.controlSm,
      constraints: const BoxConstraints(minWidth: 60),
      padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space3),
      decoration: BoxDecoration(
        color: c.statusBg(status),
        borderRadius: ElsaRadius.mdAll,
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: context.elsaText.bodySmMedium.copyWith(
            color: c.statusFg(status),
          ),
        ),
      ),
    );
  }
}
