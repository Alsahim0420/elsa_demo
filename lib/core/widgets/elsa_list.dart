import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';
import 'elsa_metric.dart';
import 'elsa_pressable.dart';
import 'elsa_switch.dart';

/// Fila clave–valor de [ElsaListGroup].
class ElsaListRow {
  const ElsaListRow({
    required this.label,
    required this.value,
    this.maxLines = 1,
    this.onTap,
  });

  final String label;
  final String value;

  /// Líneas del valor; con más de una, la fila crece (RET-011).
  final int maxLines;
  final VoidCallback? onTap;
}

/// `Componentes / Lista / ListGroup` (grupo clave–valor).
///
/// Título 16/600, separación 8. Filas de 40 separadas 2, radio 10 en el
/// grupo, padding 12. Label 14/500 `text.secondary`; valor 14/500
/// `text.brand` + CaretRight 16 verde. Fila presionada: `bg.surface-raised`.
class ElsaListGroup extends StatelessWidget {
  const ElsaListGroup({super.key, required this.rows, this.title});

  final String? title;
  final List<ElsaListRow> rows;

  /// Parte del ancho que puede ocupar el valor.
  static const double _valueMaxFraction = 0.6;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) ...[
          Semantics(header: true, child: Text(title!, style: t.titleMd)),
          const SizedBox(height: ElsaSpace.space2),
        ],
        ClipRRect(
          borderRadius: ElsaRadius.mdAll,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const SizedBox(height: ElsaSpace.space0_5),
                ElsaPressable(
                  onTap: rows[i].onTap,
                  dimWhenDisabled: false,
                  borderRadius: BorderRadius.zero,
                  semanticLabel: rows[i].value.isEmpty
                      ? rows[i].label
                      : '${rows[i].label}: ${rows[i].value}',
                  builder: (context, states) => AnimatedContainer(
                    duration: ElsaMotion.instant,
                    constraints: BoxConstraints(
                      minHeight: ElsaSize.controlMd,
                      maxHeight: rows[i].maxLines == 1
                          ? ElsaSize.controlMd
                          : double.infinity,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: ElsaSpace.space3,
                      vertical: rows[i].maxLines == 1 ? 0 : ElsaSpace.space2,
                    ),
                    color:
                        states.contains(WidgetState.pressed) ||
                            states.contains(WidgetState.hovered)
                        ? c.bgSurfaceRaised
                        : c.bgSurface,
                    child: ExcludeSemantics(
                      // Textos largos: una línea con «…»; el valor ocupa como
                      // máximo el 60 % del ancho.
                      child: LayoutBuilder(
                        builder: (context, box) => Row(
                          children: [
                            Expanded(
                              child: Text(
                                rows[i].label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.bodySmMedium.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: ElsaSpace.space4),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: box.maxWidth * _valueMaxFraction,
                              ),
                              child: Text(
                                rows[i].value,
                                maxLines: rows[i].maxLines,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: t.bodySmMedium.copyWith(
                                  color: c.textBrand,
                                ),
                              ),
                            ),
                            if (rows[i].onTap != null) ...[
                              const SizedBox(width: ElsaSpace.space2),
                              Icon(
                                ElsaIcons.caretRight,
                                size: ElsaSize.iconSm,
                                color: c.textBrand,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// `Componentes / Lista / MediaListItem` y `MediaListItem · con métrica`.
///
/// Card con padding 12 y separación 16. Miniatura 72 radio 4 (sin imagen:
/// `bg.surface-third`). Título 16/600 y fecha (CalendarDots 16 + 14/400
/// `text.secondary`, separación 6). Al final, CaretRight 16 o un bloque de
/// métrica ([metric]).
class ElsaMediaListItem extends StatelessWidget {
  const ElsaMediaListItem({
    super.key,
    required this.title,
    this.date,
    this.detail,
    this.titleMaxLines = 2,
    this.image,
    this.metric,
    this.onTap,
  });

  final String title;

  /// Fecha ya formateada («7 dic 2026»).
  final String? date;

  /// Segunda línea sin icono («Ciclismo · 184 miembros», CLUB-022).
  final String? detail;
  final int titleMaxLines;
  final ImageProvider? image;
  final ElsaMetric? metric;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;

    return ElsaPressable(
      onTap: onTap,
      dimWhenDisabled: false,
      semanticLabel: [title, ?date, ?detail].join(', '),
      builder: (context, states) => AnimatedContainer(
        duration: ElsaMotion.instant,
        padding: const EdgeInsets.all(ElsaSpace.space3),
        decoration: BoxDecoration(
          color:
              states.contains(WidgetState.pressed) ||
                  states.contains(WidgetState.hovered)
              ? c.bgSurfaceRaised
              : c.bgSurface,
          borderRadius: ElsaRadius.mdAll,
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: c.bgSurfaceThird,
                borderRadius: ElsaRadius.xsAll,
                image: image == null
                    ? null
                    : DecorationImage(image: image!, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: ElsaSpace.space4),
            Expanded(
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: t.bodyMd.copyWith(
                        fontWeight: ElsaFontWeight.semibold,
                      ),
                      maxLines: titleMaxLines,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (date != null) ...[
                      const SizedBox(height: ElsaSpace.space2),
                      Row(
                        children: [
                          Icon(
                            ElsaIcons.calendarDots,
                            size: ElsaSize.iconSm,
                            color: c.textSecondary,
                          ),
                          const SizedBox(width: ElsaSpace.space1_5),
                          Flexible(
                            child: Text(
                              date!,
                              style: t.bodySm.copyWith(color: c.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (detail != null) ...[
                      const SizedBox(height: ElsaSpace.space2),
                      Text(
                        detail!,
                        style: t.bodySm.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: ElsaSpace.space4),
            // Con letra grande o pantalla estrecha la métrica no pasa de la
            // mitad: su texto baja de línea y el título conserva su espacio.
            if (metric != null)
              Flexible(child: metric!)
            else
              Icon(
                ElsaIcons.caretRight,
                size: ElsaSize.iconSm,
                color: c.textPrimary,
              ),
          ],
        ),
      ),
    );
  }
}

/// `Componentes / Lista / DeviceRow` (ítem de dispositivo).
///
/// Fila de 48, separación 8: logo en círculo 48 `bg.canvas` (por defecto,
/// un cuadro 24 `text.secondary` radio 4), nombre 16/400 e interruptor
/// compacto (40 × 24).
class ElsaDeviceRow extends StatelessWidget {
  const ElsaDeviceRow({
    super.key,
    required this.name,
    required this.connected,
    required this.onChanged,
    this.logo,
    this.logoImage,
  });

  final String name;
  final bool connected;
  final ValueChanged<bool>? onChanged;

  /// Logo de 24 × 24 de la integración.
  final Widget? logo;

  /// Logo redondo de 40 que llena el círculo (Garmin, Strava, Polar,
  /// Wahoo en «02 · Onboarding»). Tiene prioridad sobre [logo].
  final ImageProvider? logoImage;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return SizedBox(
      height: ElsaSize.controlLg,
      child: Row(
        children: [
          Container(
            width: ElsaSize.controlLg,
            height: ElsaSize.controlLg,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.bgCanvas,
              shape: BoxShape.circle,
            ),
            child: logoImage != null
                ? ClipOval(
                    child: Image(
                      image: logoImage!,
                      width: ElsaSize.iconXl,
                      height: ElsaSize.iconXl,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  )
                : SizedBox.square(
                    dimension: ElsaSize.iconLg,
                    child:
                        logo ??
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.textSecondary,
                            borderRadius: ElsaRadius.xsAll,
                          ),
                        ),
                  ),
          ),
          const SizedBox(width: ElsaSpace.space2),
          Expanded(child: Text(name, style: context.elsaText.bodyMd)),
          const SizedBox(width: ElsaSpace.space2),
          ElsaToggle(
            value: connected,
            onChanged: onChanged,
            size: ElsaToggleSize.compact,
            semanticLabel: name,
          ),
        ],
      ),
    );
  }
}
