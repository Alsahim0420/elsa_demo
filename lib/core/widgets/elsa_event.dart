import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_badge.dart';
import 'elsa_card.dart';
import 'elsa_icons.dart';
import 'elsa_progress.dart';
import 'elsa_button.dart';

/// Insignia de una tarjeta de evento: texto y estado («OFICIAL», «Hoy»,
/// «Cupo lleno», «Cancelado»…).
typedef ElsaEventBadge = ({String label, ElsaStatus status});

/// Tarjeta de un evento (EVT-002): insignias, nombre, «dom 29 nov · 6:00 ·
/// Avanzado», «90 km · 37 inscritos» y, si se puede, «Inscribirme →».
/// [muted] apaga el texto (cancelado o finalizado).
class ElsaEventCard extends StatelessWidget {
  const ElsaEventCard({
    super.key,
    required this.title,
    required this.when,
    this.badges = const [],
    this.facts,
    this.capacity,
    this.actionLabel,
    this.onAction,
    this.onTap,
    this.muted = false,
  });

  final String title;
  final String when;
  final List<ElsaEventBadge> badges;
  final String? facts;
  final String? capacity;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final secondary = t.bodySm.copyWith(color: c.textSecondary);
    return ElsaCard(
      onTap: onTap,
      semanticLabel: [title, when, ?facts, ?capacity].join(', '),
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (badges.isNotEmpty) ...[
            Wrap(
              spacing: ElsaSpace.space2,
              runSpacing: ElsaSpace.space2,
              children: [
                for (final b in badges)
                  ElsaBadge(label: b.label, status: b.status),
              ],
            ),
            const SizedBox(height: ElsaSpace.space2),
          ],
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.titleMd.copyWith(
              color: muted ? c.textSecondary : c.textPrimary,
            ),
          ),
          const SizedBox(height: ElsaSpace.space1),
          Text(when, style: secondary),
          if (facts != null || capacity != null) ...[
            const SizedBox(height: ElsaSpace.space1),
            Text([?facts, ?capacity].join(' · '), style: secondary),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            ElsaLinkArrow(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

/// Cabecera de mes de la lista (EVT-002): «NOVIEMBRE 2026 · 2».
class ElsaMonthHeader extends StatelessWidget {
  const ElsaMonthHeader({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.only(
        top: ElsaSpace.space2,
        bottom: ElsaSpace.space2,
      ),
      child: Text(
        label,
        style: context.elsaText.labelCaps.copyWith(
          color: context.elsaColors.textSecondary,
        ),
      ),
    ),
  );
}

/// Cupo del evento (EVT-010): «37 / 100 inscritos» con la barra; sin
/// [value] (ilimitado) solo el texto.
class ElsaEventCapacity extends StatelessWidget {
  const ElsaEventCapacity({super.key, required this.label, this.value});

  final String label;

  /// De 0 a 1.
  final double? value;

  @override
  Widget build(BuildContext context) => value == null
      ? Text(label, style: context.elsaText.bodySmMedium)
      : ElsaProgressBar(value: value!.clamp(0, 1), label: label);
}

/// Reglas del evento (EVT-005 y 010): una por línea con viñeta.
class ElsaRulesList extends StatelessWidget {
  const ElsaRulesList({
    super.key,
    required this.rules,
    this.onRemove,
    this.removeLabel = _same,
  });

  final List<String> rules;

  /// En el formulario: quitar la regla i.
  final ValueChanged<int>? onRemove;

  /// «Quitar regla …» para lectores de pantalla.
  final String Function(String rule) removeLabel;

  static String _same(String rule) => rule;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, r) in rules.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space1),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: ElsaSpace.space0_5),
                  child: Icon(
                    ElsaIcons.check,
                    size: ElsaSize.iconSm,
                    color: c.textBrand,
                  ),
                ),
                const SizedBox(width: ElsaSpace.space2),
                Expanded(child: Text(r, style: t.bodySm)),
                if (onRemove != null)
                  ElsaIconButton(
                    icon: ElsaIcons.x,
                    size: ElsaSize.iconSm,
                    color: c.textSecondary,
                    semanticLabel: removeLabel(r),
                    onPressed: () => onRemove!(i),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Tarjeta del sorteo (EVT-010 y 032): «Sorteo activo · cierra…», título,
/// mensaje, premio y pie («Eres 1 de 37 · 3% de probabilidad»).
class ElsaRaffleCard extends StatelessWidget {
  const ElsaRaffleCard({
    super.key,
    required this.overline,
    required this.title,
    required this.message,
    this.prize,
    this.footer,
    this.rows = const [],
    this.status = ElsaStatus.success,
  });

  final String overline;
  final String title;
  final String message;
  final String? prize;
  final String? footer;

  /// Ganadores («#1 · Laura Gómez — Casco de ruta»).
  final List<String> rows;
  final ElsaStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final secondary = t.bodySm.copyWith(color: c.textSecondary);
    return ElsaCard(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ElsaIcons.trophy, size: ElsaSize.iconSm, color: c.textBrand),
              const SizedBox(width: ElsaSpace.space2),
              Expanded(child: Text(overline, style: t.caption)),
            ],
          ),
          const SizedBox(height: ElsaSpace.space2),
          ElsaBadge(label: title, status: status),
          const SizedBox(height: ElsaSpace.space2),
          Text(message, style: t.bodySm),
          if (prize != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            Text(prize!, style: t.bodySmSemibold),
          ],
          for (final r in rows) ...[
            const SizedBox(height: ElsaSpace.space1),
            Text(r, style: t.bodySm),
          ],
          if (footer != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            Text(footer!, style: secondary),
          ],
        ],
      ),
    );
  }
}

/// Resultado de leer una entrada (EVT-026): «VÁLIDO», «YA USADO», «NO
/// VÁLIDO», «NO ENCONTRADA» o «SIN QR», con el nombre y los detalles.
class ElsaCheckInResult extends StatelessWidget {
  const ElsaCheckInResult({
    super.key,
    required this.label,
    required this.status,
    this.title,
    this.lines = const [],
  });

  final String label;
  final ElsaStatus status;
  final String? title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final (fg, bg, icon) = switch (status) {
      ElsaStatus.success => (
        c.statusSuccessFg,
        c.statusSuccessBg,
        ElsaIcons.checkCircle,
      ),
      ElsaStatus.warning => (
        c.statusWarningFg,
        c.statusWarningBg,
        ElsaIcons.warning,
      ),
      ElsaStatus.danger => (
        c.statusDangerFg,
        c.statusDangerBg,
        ElsaIcons.warningCircle,
      ),
      ElsaStatus.info => (c.statusInfoFg, c.statusInfoBg, ElsaIcons.info),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: bg, borderRadius: ElsaRadius.lgAll),
        child: Padding(
          padding: const EdgeInsets.all(ElsaSpace.space4),
          child: Column(
            children: [
              Icon(icon, size: ElsaSize.iconXl, color: fg),
              const SizedBox(height: ElsaSpace.space2),
              Text(label, style: t.titleSection.copyWith(color: fg)),
              if (title != null) ...[
                const SizedBox(height: ElsaSpace.space2),
                Text(title!, style: t.titleMd, textAlign: TextAlign.center),
              ],
              for (final l in lines) ...[
                const SizedBox(height: ElsaSpace.space1),
                Text(
                  l,
                  textAlign: TextAlign.center,
                  style: t.bodySm.copyWith(color: c.textSecondary),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
