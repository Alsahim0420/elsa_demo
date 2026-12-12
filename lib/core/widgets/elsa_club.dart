import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_button.dart';
import 'elsa_card.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';
import 'elsa_social.dart';

/// Logo de un club: cuadro `bg.surface-third` de radio 10. Sin imagen (o si
/// no carga) muestra las iniciales.
class ElsaClubLogo extends StatelessWidget {
  const ElsaClubLogo({
    super.key,
    required this.name,
    this.image,
    this.size = large,
  });

  final String name;
  final ImageProvider? image;
  final double size;

  /// CLUB-021 (Inicio) y CLUB-023 (cabecera).
  static const double small = 56;
  static const double large = 72;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final initials = Center(
      child: Text(
        ElsaPersonPhoto.initialsOf(name),
        style: t.titleMd.copyWith(color: c.textSecondary),
      ),
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: ElsaRadius.mdAll,
        child: Container(
          width: size,
          height: size,
          color: c.bgSurfaceThird,
          child: image == null
              ? initials
              : Image(
                  image: image!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => initials,
                ),
        ),
      ),
    );
  }
}

/// Cabecera de un club (CLUB-023): logo 72, nombre `title.section` y
/// «Público · 184 miembros · Miembro» en 14/400 `text.secondary`.
class ElsaClubHeader extends StatelessWidget {
  const ElsaClubHeader({
    super.key,
    required this.name,
    required this.detail,
    this.image,
  });

  final String name;
  final String detail;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final t = context.elsaText;
    return Row(
      children: [
        ElsaClubLogo(name: name, image: image),
        const SizedBox(width: ElsaSpace.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(name, style: t.titleSection)),
              const SizedBox(height: ElsaSpace.space1),
              Text(
                detail,
                style: t.bodySm.copyWith(
                  color: context.elsaColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Club del carrusel de Inicio (CLUB-021): 64 de ancho, logo 56 y el nombre
/// centrado debajo.
class ElsaClubTile extends StatelessWidget {
  const ElsaClubTile({
    super.key,
    required this.name,
    required this.onTap,
    this.image,
  });

  final String name;
  final ImageProvider? image;
  final VoidCallback? onTap;

  static const double width = 64;

  @override
  Widget build(BuildContext context) => ElsaPressable(
    onTap: onTap,
    semanticLabel: name,
    builder: (context, _) => SizedBox(
      width: width,
      child: Column(
        children: [
          ElsaClubLogo(name: name, image: image, size: ElsaClubLogo.small),
          const SizedBox(height: ElsaSpace.space1_5),
          ExcludeSemantics(
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.elsaText.caption.copyWith(
                color: context.elsaColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Persona que pide entrar, en [ElsaRequestsCard].
class ElsaRequestRow {
  const ElsaRequestRow({
    required this.name,
    required this.onAccept,
    required this.onReject,
  });

  final String name;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
}

/// «Solicitudes pendientes (2)» (CLUB-027): título en mayúsculas y una fila
/// por persona con «Aceptar» y «Rechazar». Con letra grande los botones
/// bajan de línea.
class ElsaRequestsCard extends StatelessWidget {
  const ElsaRequestsCard({
    super.key,
    required this.title,
    required this.acceptLabel,
    required this.rejectLabel,
    required this.rows,
  });

  final String title;
  final String acceptLabel;
  final String rejectLabel;
  final List<ElsaRequestRow> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.elsaText;
    return ElsaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space4,
        vertical: ElsaSpace.space3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title.toUpperCase(),
            style: t.labelCaps.copyWith(
              color: context.elsaColors.textSecondary,
            ),
          ),
          for (final r in rows) ...[
            const SizedBox(height: ElsaSpace.space2),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: ElsaSpace.space2,
              runSpacing: ElsaSpace.space1,
              children: [
                Text(r.name, style: t.titleMd),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ElsaButton(
                      label: acceptLabel,
                      semanticLabel: '$acceptLabel: ${r.name}',
                      variant: ElsaButtonVariant.outlineBrand,
                      onPressed: r.onAccept,
                    ),
                    ElsaButton(
                      label: rejectLabel,
                      semanticLabel: '$rejectLabel: ${r.name}',
                      variant: ElsaButtonVariant.text,
                      onPressed: r.onReject,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Destacado del club (CLUB-023): «Fijado», el texto y, según el tipo, la
/// foto (icono Eye mientras no haya) o el recuadro de la ruta con el texto
/// debajo.
class ElsaHighlightCard extends StatelessWidget {
  const ElsaHighlightCard.text({super.key, required this.text, this.pinned})
    : panelIcon = null,
      panelLabel = null,
      image = null;

  const ElsaHighlightCard.photo({
    super.key,
    required this.text,
    required String this.panelLabel,
    this.pinned,
    this.image,
  }) : panelIcon = ElsaIcons.eye;

  const ElsaHighlightCard.route({
    super.key,
    required this.text,
    required String this.panelLabel,
    this.pinned,
  }) : panelIcon = ElsaIcons.mapPin,
       image = null;

  final String text;

  /// «Fijado»; `null` si no lo está.
  final String? pinned;
  final IconData? panelIcon;
  final String? panelLabel;
  final ImageProvider? image;

  static const double _panelHeight = 160;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    const gap = SizedBox(height: ElsaSpace.space2);
    final route = panelIcon == ElsaIcons.mapPin;

    Widget empty() => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(panelIcon, size: ElsaSize.iconLg, color: c.textSecondary),
        if (route) ...[
          gap,
          Text(panelLabel!, style: t.caption.copyWith(color: c.textSecondary)),
        ],
      ],
    );

    final body = Text(text, style: t.bodySm);
    return ElsaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space4,
        vertical: ElsaSpace.space3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pinned != null) ...[
            Text(pinned!, style: t.label.copyWith(color: c.textSecondary)),
            gap,
          ],
          if (!route) body,
          if (panelIcon != null) ...[
            if (!route) gap,
            Semantics(
              image: true,
              label: panelLabel,
              excludeSemantics: true,
              child: ClipRRect(
                borderRadius: ElsaRadius.mdAll,
                child: Container(
                  height: _panelHeight,
                  color: c.bgCanvas,
                  child: image == null
                      ? empty()
                      : Image(
                          image: image!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => empty(),
                        ),
                ),
              ),
            ),
          ],
          if (route) ...[gap, body],
        ],
      ),
    );
  }
}

/// Dato con icono de un evento (CLUB-024): fecha o lugar.
class ElsaFactLine extends StatelessWidget {
  const ElsaFactLine({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Row(
      children: [
        Icon(icon, size: ElsaSize.iconMd, color: c.textSecondary),
        const SizedBox(width: ElsaSpace.space2),
        Expanded(child: Text(text, style: context.elsaText.bodySm)),
      ],
    );
  }
}

/// Hueco del código QR (CLUB-035): 240 × 240 `bg.surface-inset`, igual que
/// en Penpot. El código de verdad necesita un paquete.
class ElsaCodePanel extends StatelessWidget {
  const ElsaCodePanel({super.key, required this.label});

  final String label;

  static const double size = 240;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.bgSurfaceInset,
        borderRadius: ElsaRadius.mdAll,
      ),
      child: Text(
        label,
        style: context.elsaText.caption.copyWith(color: c.textSecondary),
      ),
    );
  }
}
