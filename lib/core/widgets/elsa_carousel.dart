import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_progress.dart';

/// Carrusel de tarjetas con [ElsaPageIndicator] debajo (Entreno · Hoy).
///
/// Se pasa de tarjeta deslizando a los lados o tocando los dots. Cada
/// tarjeta conserva su alto: el carrusel se ajusta a la visible (250 ms,
/// fundido; al instante si se reduce movimiento). El indicador va 12 más
/// abajo, centrado. Lectores de pantalla: «aumentar» y «disminuir» cambian
/// de tarjeta.
class ElsaCarousel extends StatelessWidget {
  const ElsaCarousel({
    super.key,
    required this.pages,
    required this.index,
    required this.onChanged,
    required this.semanticLabel,
  });

  final List<Widget> pages;
  final int index;
  final ValueChanged<int> onChanged;

  /// Qué muestra («Estado de hoy»); se lee con «Página 1 de 3».
  final String semanticLabel;

  static const double _swipeVelocity = 200;

  void _go(int i) {
    if (i >= 0 && i < pages.length && i != index) onChanged(i);
  }

  @override
  Widget build(BuildContext context) {
    final duration = ElsaMotion.durationOf(context, ElsaMotion.normal);
    final current = index.clamp(0, pages.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: semanticLabel,
          value: 'Página ${current + 1} de ${pages.length}',
          increasedValue: current < pages.length - 1
              ? 'Página ${current + 2} de ${pages.length}'
              : null,
          decreasedValue: current > 0
              ? 'Página $current de ${pages.length}'
              : null,
          onIncrease: current < pages.length - 1
              ? () => _go(current + 1)
              : null,
          onDecrease: current > 0 ? () => _go(current - 1) : null,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v < -_swipeVelocity) _go(current + 1);
              if (v > _swipeVelocity) _go(current - 1);
            },
            child: AnimatedSize(
              duration: duration,
              curve: ElsaMotion.standard,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: duration,
                switchInCurve: ElsaMotion.fade,
                switchOutCurve: ElsaMotion.fade,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...previous, ?current],
                ),
                child: KeyedSubtree(
                  key: ValueKey(current),
                  child: pages[current],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: ElsaSpace.space1),
        Center(
          child: ElsaPageIndicator(
            count: pages.length,
            index: current,
            onSelected: _go,
          ),
        ),
      ],
    );
  }
}
