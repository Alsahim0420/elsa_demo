import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Deslizar para refrescar (propuesto: Penpot solo lo menciona, «Desliza
/// para refrescar»). Indicador de Material con los colores del tema: arco
/// `bg.brand` sobre `bg.surface-raised`.
class ElsaRefresh extends StatelessWidget {
  const ElsaRefresh({super.key, required this.onRefresh, required this.child});

  /// El indicador sigue girando hasta que termina.
  final Future<void> Function() onRefresh;

  /// Debe desplazarse siempre (p. ej. `AlwaysScrollableScrollPhysics`).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: c.bgBrand,
      backgroundColor: c.bgSurfaceRaised,
      child: child,
    );
  }
}
