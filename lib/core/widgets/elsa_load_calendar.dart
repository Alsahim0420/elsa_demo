import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';

/// Día de una semana abierta en [ElsaLoadCalendar].
class ElsaLoadDay {
  const ElsaLoadDay({required this.label, required this.value, this.onTap});

  /// «Lun 23».
  final String label;

  /// «Rodaje Z2 · 1h 30m» o «Sin sesiones».
  final String value;

  /// Abre la sesión del día (si hay una).
  final VoidCallback? onTap;
}

/// Semana de [ElsaLoadCalendar].
class ElsaLoadWeek {
  const ElsaLoadWeek({
    required this.label,
    required this.value,
    this.current = false,
    this.days = const [],
  });

  /// «2 nov a 8 nov».
  final String label;

  /// «5h 20m · 340 TSS» o «6h 30m planificadas».
  final String value;

  /// Semana actual: fila en `bg.selected` con el valor en `text.brand`.
  final bool current;
  final List<ElsaLoadDay> days;
}

/// `Calendario de carga (SD 11.18)`.
///
/// Filas de 48 (padding 0 × 12, radio 10) con el rango a la izquierda en
/// 14/500 y la carga a la derecha en 14 `text.secondary`, separadas 4. La
/// semana actual se resalta. Al tocar una semana se despliegan sus días
/// (250 ms; al instante si se reduce movimiento) en filas de 40 con el día
/// en caption y la sesión a la derecha.
class ElsaLoadCalendar extends StatelessWidget {
  const ElsaLoadCalendar({
    super.key,
    required this.weeks,
    required this.expandedIndex,
    required this.onToggle,
  });

  final List<ElsaLoadWeek> weeks;
  final int? expandedIndex;
  final ValueChanged<int>? onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final duration = ElsaMotion.durationOf(context, ElsaMotion.normal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < weeks.length; i++) ...[
          if (i > 0) const SizedBox(height: ElsaSpace.space1),
          Semantics(
            expanded: weeks[i].days.isEmpty ? null : expandedIndex == i,
            child: ElsaPressable(
              onTap: onToggle == null || weeks[i].days.isEmpty
                  ? null
                  : () => onToggle!(i),
              dimWhenDisabled: false,
              semanticLabel: '${weeks[i].label}: ${weeks[i].value}',
              builder: (context, states) {
                final w = weeks[i];
                final pressed =
                    states.contains(WidgetState.pressed) ||
                    states.contains(WidgetState.hovered);
                return Container(
                  constraints: const BoxConstraints(
                    minHeight: ElsaSize.controlLg,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: ElsaSpace.space3,
                    vertical: ElsaSpace.space2,
                  ),
                  decoration: BoxDecoration(
                    color: w.current
                        ? c.bgSelected
                        : (pressed ? c.bgSurfaceThird : c.bgSurfaceRaised),
                    borderRadius: ElsaRadius.mdAll,
                    border: w.current ? Border.all(color: c.borderBrand) : null,
                  ),
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        Expanded(child: Text(w.label, style: t.bodySmMedium)),
                        const SizedBox(width: ElsaSpace.space2),
                        Flexible(
                          child: Text(
                            w.value,
                            textAlign: TextAlign.end,
                            style: t.bodySm.copyWith(
                              color: w.current ? c.textBrand : c.textSecondary,
                            ),
                          ),
                        ),
                        if (w.days.isNotEmpty) ...[
                          const SizedBox(width: ElsaSpace.space2),
                          Icon(
                            expandedIndex == i
                                ? ElsaIcons.caretUp
                                : ElsaIcons.caretDown,
                            size: ElsaSize.iconSm,
                            color: c.textSecondary,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          AnimatedSize(
            duration: duration,
            curve: ElsaMotion.standard,
            alignment: Alignment.topCenter,
            child: expandedIndex == i
                ? Padding(
                    padding: const EdgeInsets.only(top: ElsaSpace.space1),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final d in weeks[i].days) _DayRow(day: d),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day});
  final ElsaLoadDay day;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaPressable(
      onTap: day.onTap,
      dimWhenDisabled: false,
      isButton: day.onTap != null,
      semanticLabel: '${day.label}: ${day.value}',
      builder: (context, _) => Container(
        constraints: const BoxConstraints(minHeight: ElsaSize.controlMd),
        padding: const EdgeInsets.symmetric(
          horizontal: ElsaSpace.space3,
          vertical: ElsaSpace.space2,
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              SizedBox(
                width: 56,
                child: Text(
                  day.label,
                  style: t.caption.copyWith(color: c.textSecondary),
                ),
              ),
              const SizedBox(width: ElsaSpace.space2),
              Expanded(
                child: Text(
                  day.value,
                  textAlign: TextAlign.end,
                  style: t.bodySm.copyWith(
                    color: day.onTap != null ? c.textPrimary : c.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
