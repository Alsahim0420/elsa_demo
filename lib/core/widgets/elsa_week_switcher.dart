import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_button.dart';
import 'elsa_icons.dart';

/// Selector de semana: ‹ rango › (Entreno · Semana, «Volumen»).
///
/// Flechas [ElsaIconButton] de 24 (área de 44) a los lados y el rango en
/// `title.md` centrado. `null` en [onPrevious] o [onNext] deshabilita esa
/// flecha (límite de semanas).
class ElsaWeekSwitcher extends StatelessWidget {
  const ElsaWeekSwitcher({
    super.key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
    required this.previousLabel,
    required this.nextLabel,
  });

  /// «23 nov a 29 nov».
  final String label;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Para lectores de pantalla: «Semana anterior», «Semana siguiente».
  final String previousLabel;
  final String nextLabel;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ElsaIconButton(
        icon: ElsaIcons.caretLeft,
        semanticLabel: previousLabel,
        onPressed: onPrevious,
      ),
      Expanded(
        child: Semantics(
          liveRegion: true,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: context.elsaText.titleMd,
          ),
        ),
      ),
      ElsaIconButton(
        icon: ElsaIcons.caretRight,
        semanticLabel: nextLabel,
        onPressed: onNext,
      ),
    ],
  );
}
