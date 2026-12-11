import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Una fila de [ElsaZoneList]: nombre, rango y, al editar, su campo.
class ElsaZoneItem {
  const ElsaZoneItem({required this.name, required this.range, this.editor});

  /// «Zona 1 · recuperación activa».
  final String name;

  /// «Menos de 132 W», «132 a 180 W»…
  final String range;

  /// Campo para ajustar la zona (propuesto, no está en Penpot).
  final Widget? editor;
}

/// `Mis zonas (SD 11.18)`: una fila por zona con la barra de su color
/// (`color.data.zone.*`), el nombre y el rango a la derecha. Card
/// `bg.surface`, radio 10, padding 12 y separación 12.
///
/// Con más de seis zonas repite el último color. La zona 6 usa
/// `color.data.zone.6`, propuesto (Penpot define cinco).
class ElsaZoneList extends StatelessWidget {
  const ElsaZoneList({super.key, required this.zones, this.header});

  final List<ElsaZoneItem> zones;

  /// Texto sobre las zonas («Umbral de referencia: FTP 240 W»).
  final String? header;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final colors = c.dataZones;
    return Container(
      padding: const EdgeInsets.all(ElsaSpace.space3),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: ElsaRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null) ...[
            Text(header!, style: t.bodySmMedium),
            const SizedBox(height: ElsaSpace.space3),
          ],
          for (var i = 0; i < zones.length; i++) ...[
            if (i > 0) const SizedBox(height: ElsaSpace.space3),
            _ZoneRow(
              item: zones[i],
              color: colors[i < colors.length ? i : colors.length - 1],
            ),
          ],
        ],
      ),
    );
  }
}

class _ZoneRow extends StatelessWidget {
  const _ZoneRow({required this.item, required this.color});

  final ElsaZoneItem item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: ElsaSpace.space1,
                height: ElsaSize.iconLg,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: ElsaRadius.xsAll,
                ),
              ),
              const SizedBox(width: ElsaSpace.space2),
              Expanded(child: Text(item.name, style: t.bodySm)),
              const SizedBox(width: ElsaSpace.space3),
              Flexible(
                child: Text(
                  item.range,
                  textAlign: TextAlign.end,
                  style: t.bodySmSemibold.copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
        ),
        if (item.editor != null) ...[
          const SizedBox(height: ElsaSpace.space2),
          Padding(
            padding: const EdgeInsets.only(left: ElsaSpace.space3),
            child: item.editor,
          ),
        ],
      ],
    );
  }
}
