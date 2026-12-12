import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_button.dart';
import 'elsa_card.dart';
import 'elsa_icons.dart';
import 'elsa_metric.dart';
import 'elsa_pressable.dart';
import 'elsa_states.dart';

/// `Avatar 24 (SD 11.26)` y `Foto` de `Ítem de persona · MediaListItem`.
///
/// Sin foto: iniciales `text.brand` sobre `bg.selected`. Círculo de 24 con
/// `label.semibold`, o cuadro de 48 radio 10 con `title.md`. Si la foto no
/// carga se ven las iniciales.
class ElsaPersonPhoto extends StatelessWidget {
  const ElsaPersonPhoto({super.key, required this.name, this.image})
    : _large = false;

  /// Cuadro de 48 (filas de personas).
  const ElsaPersonPhoto.large({super.key, required this.name, this.image})
    : _large = true;

  final String name;
  final ImageProvider? image;
  final bool _large;

  static String initialsOf(String name) => [
    for (final w in name.trim().split(RegExp(r'\s+')).take(2))
      if (w.isNotEmpty) w[0].toUpperCase(),
  ].join();

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final size = _large ? ElsaSize.controlLg : ElsaSize.iconLg;
    final initials = Center(
      child: Text(
        initialsOf(name),
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: (_large ? t.titleMd : t.labelSemibold).copyWith(
          color: c.textBrand,
        ),
      ),
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: _large ? ElsaRadius.mdAll : ElsaRadius.fullAll,
        child: Container(
          width: size,
          height: size,
          color: c.bgSelected,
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

/// `Cabecera` de la tarjeta de actividad: avatar 24, nombre `title.md`,
/// momento `body.sm` `text.secondary` e icono de 16 a la derecha;
/// separación 8.
class ElsaAuthorHeader extends StatelessWidget {
  const ElsaAuthorHeader({
    super.key,
    required this.name,
    required this.detail,
    this.image,
    this.icon,
    this.iconLabel,
    this.onTap,
  });

  final String name;

  /// «hace 2 h».
  final String detail;
  final ImageProvider? image;

  /// Deporte o tipo de publicación.
  final IconData? icon;
  final String? iconLabel;

  /// Abre el perfil de la persona.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Row(
      children: [
        Expanded(
          child: ElsaPressable(
            onTap: onTap,
            dimWhenDisabled: false,
            isButton: onTap != null,
            borderRadius: ElsaRadius.xsAll,
            semanticLabel: '$name, $detail',
            builder: (context, _) => ExcludeSemantics(
              child: Row(
                children: [
                  ElsaPersonPhoto(name: name, image: image),
                  const SizedBox(width: ElsaSpace.space2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: t.titleMd,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          detail,
                          style: t.bodySm.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (icon != null) ...[
          const SizedBox(width: ElsaSpace.space2),
          Icon(
            icon,
            size: ElsaSize.iconSm,
            color: c.textSecondary,
            semanticLabel: iconLabel,
          ),
        ],
      ],
    );
  }
}

/// Panel de la tarjeta: `Mapa de ruta (SD 11.18)` de 220 y `Gráfica de FC`
/// de 160. Fondo `bg.canvas`, radio 10, icono 24 `text.brand` y texto
/// `caption` `text.secondary` (separación 8), como en Penpot. El mapa y la
/// gráfica reales irán aquí dentro.
class ElsaActivityPanel extends StatelessWidget {
  const ElsaActivityPanel.route({super.key, required this.label})
    : icon = ElsaIcons.mapPin,
      height = 220;

  const ElsaActivityPanel.heartRate({super.key, required this.label})
    : icon = ElsaIcons.chartLineUp,
      height = 160;

  final String label;
  final IconData icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: c.bgCanvas,
        borderRadius: ElsaRadius.mdAll,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: ElsaSize.iconLg, color: c.textBrand),
          const SizedBox(height: ElsaSpace.space2),
          Text(
            label,
            style: context.elsaText.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Foto de una publicación (propuesto): 220 de alto, radio 10. Esqueleto
/// mientras carga; si falla, icono y [errorLabel].
class ElsaPostPhoto extends StatelessWidget {
  const ElsaPostPhoto({
    super.key,
    required this.image,
    required this.semanticLabel,
    required this.errorLabel,
  });

  final ImageProvider image;
  final String semanticLabel;
  final String errorLabel;

  static const double height = 220;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return ClipRRect(
      borderRadius: ElsaRadius.mdAll,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Image(
          image: image,
          fit: BoxFit.cover,
          semanticLabel: semanticLabel,
          frameBuilder: (_, child, frame, sync) => sync || frame != null
              ? child
              : const ElsaSkeleton(height: height),
          errorBuilder: (_, _, _) => Container(
            color: c.bgCanvas,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  ElsaIcons.image,
                  size: ElsaSize.iconLg,
                  color: c.textSecondary,
                ),
                const SizedBox(height: ElsaSpace.space2),
                Text(
                  errorLabel,
                  style: context.elsaText.caption.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `Acciones` de la tarjeta (FEED-007): Heart, ChatCircleDots y
/// ShareNetwork de 24 con su número a 4; separación 16.
///
/// Con [liked] el corazón y su número van en `text.brand`. Los iconos miden
/// 24 pero el área táctil es de 44 de alto: la fila ocupa esos 44.
class ElsaReactionBar extends StatelessWidget {
  const ElsaReactionBar({
    super.key,
    required this.likes,
    required this.comments,
    required this.liked,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.likeLabel,
    required this.commentLabel,
    required this.shareLabel,
  });

  final String likes;
  final String comments;
  final bool liked;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;

  /// Textos para lectores de pantalla («Me gusta, 3»).
  final String likeLabel;
  final String commentLabel;
  final String shareLabel;

  /// Lo que sobresale el área táctil por arriba y por abajo del icono.
  static const double overflow = (ElsaSize.touch - ElsaSize.iconLg) / 2;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Row(
      children: [
        _Reaction(
          icon: ElsaIcons.heart,
          value: likes,
          color: liked ? c.textBrand : c.textSecondary,
          label: likeLabel,
          toggled: liked,
          first: true,
          onTap: onLike,
        ),
        _Reaction(
          icon: ElsaIcons.chatCircleDots,
          value: comments,
          color: c.textSecondary,
          label: commentLabel,
          onTap: onComment,
        ),
        _Reaction(
          icon: ElsaIcons.shareNetwork,
          color: c.textSecondary,
          label: shareLabel,
          onTap: onShare,
        ),
      ],
    );
  }
}

class _Reaction extends StatelessWidget {
  const _Reaction({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.value,
    this.toggled,
    this.first = false,
  });

  final IconData icon;
  final String? value;
  final Color color;
  final String label;
  final bool? toggled;
  final bool first;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(icon, size: ElsaSize.iconLg, color: color);
    return ElsaPressable(
      onTap: onTap,
      semanticLabel: label,
      toggled: toggled,
      builder: (context, _) => ExcludeSemantics(
        child: Container(
          height: ElsaSize.touch,
          padding: EdgeInsets.only(
            left: first ? 0 : ElsaSpace.space2,
            right: ElsaSpace.space2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (toggled == null) glyph else _Pop(on: toggled!, child: glyph),
              if (value != null) ...[
                const SizedBox(width: ElsaSpace.space1),
                Text(
                  value!,
                  style: context.elsaText.bodySm.copyWith(color: color),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Salto corto del corazón al dar «me gusta» (nada con movimiento
/// reducido, ni al pintarse por primera vez).
class _Pop extends StatefulWidget {
  const _Pop({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  State<_Pop> createState() => _PopState();
}

class _PopState extends State<_Pop> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: ElsaMotion.normal,
    value: 1,
  );
  late final _scale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 1.25, end: 1.0), weight: 1),
  ]).animate(CurvedAnimation(parent: _controller, curve: ElsaMotion.standard));

  @override
  void didUpdateWidget(_Pop old) {
    super.didUpdateWidget(old);
    if (widget.on && !old.on && !ElsaMotion.reduce(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}

/// `Tarjeta de actividad` (FEED-002, FEED-003 y FEED-007).
///
/// Fondo `bg.surface`, radio 10, padding 12 · 16, separación 16: cabecera,
/// título `title.md.medium`, [media] (panel o foto), cifras separadas 24 y
/// acciones. Debajo, [footnote] en `label` («Sé el primero en dar me
/// gusta»). [text] es propuesto (publicaciones de texto y logros).
class ElsaActivityCard extends StatelessWidget {
  const ElsaActivityCard({
    super.key,
    required this.header,
    required this.reactions,
    this.title,
    this.text,
    this.textMaxLines,
    this.media = const [],
    this.metrics = const [],
    this.footnote,
    this.onTap,
  });

  final ElsaAuthorHeader header;
  final ElsaReactionBar reactions;
  final String? title;
  final String? text;

  /// `null`: el texto completo.
  final int? textMaxLines;
  final List<Widget> media;
  final List<ElsaMetric> metrics;
  final String? footnote;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.elsaText;
    const gap = SizedBox(height: ElsaSpace.space4);
    // La fila de acciones ya trae 10 de aire arriba y abajo.
    const tightGap = SizedBox(
      height: ElsaSpace.space4 - ElsaReactionBar.overflow,
    );
    return ElsaCard(
      onTap: onTap,
      padding: EdgeInsets.fromLTRB(
        ElsaSpace.space4,
        ElsaSpace.space3,
        ElsaSpace.space4,
        footnote == null
            ? ElsaSpace.space3 - ElsaReactionBar.overflow
            : ElsaSpace.space3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          if (title != null) ...[gap, Text(title!, style: t.titleMdMedium)],
          if (text != null) ...[
            gap,
            Text(
              text!,
              style: t.bodySm,
              maxLines: textMaxLines,
              overflow: textMaxLines == null ? null : TextOverflow.ellipsis,
            ),
          ],
          for (final m in media) ...[gap, m],
          if (metrics.isNotEmpty) ...[
            gap,
            Wrap(
              spacing: ElsaSpace.space6,
              runSpacing: ElsaSpace.space3,
              children: metrics,
            ),
          ],
          tightGap,
          reactions,
          if (footnote != null) ...[
            tightGap,
            Text(
              footnote!,
              style: t.label.copyWith(color: context.elsaColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// `Botón · outline.brand · Seguir` y su estado `Seleccionado · Siguiendo`
/// (FEED-011): 112 × 48, borde `border.brand`, texto `text.brand`;
/// siguiendo, con fondo `bg.selected`.
class ElsaFollowButton extends StatelessWidget {
  const ElsaFollowButton({
    super.key,
    required this.label,
    required this.following,
    required this.onPressed,
    this.semanticLabel,
    this.expand = false,
  });

  final String label;
  final bool following;
  final VoidCallback? onPressed;

  /// Con el nombre de la persona: «Seguir a Carlos Mejía».
  final String? semanticLabel;
  final bool expand;

  static const double width = 112;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return ElsaPressable(
      onTap: onPressed,
      semanticLabel: semanticLabel ?? label,
      toggled: following,
      builder: (context, states) => AnimatedContainer(
        duration: ElsaMotion.durationOf(context, ElsaMotion.fast),
        width: expand ? double.infinity : width,
        constraints: const BoxConstraints(minHeight: ElsaSize.controlLg),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: following
              ? c.bgSelected
              : states.contains(WidgetState.pressed) ||
                    states.contains(WidgetState.hovered)
              ? c.bgSurfaceRaised
              : c.bgSurfaceRaised.withValues(alpha: 0),
          borderRadius: ElsaRadius.mdAll,
          border: Border.all(
            color: c.borderBrand,
            width: ElsaBorderWidth.defaultWidth,
          ),
        ),
        child: ExcludeSemantics(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.elsaText.bodySmMedium.copyWith(color: c.textBrand),
          ),
        ),
      ),
    );
  }
}

/// `Ítem de persona · MediaListItem (SD 11.13)` (FEED-011): foto 48, nombre
/// `title.md` y detalle `body.sm` `text.secondary` (separación 2), con la
/// acción a la derecha. Padding vertical 8, separación 12.
class ElsaAthleteRow extends StatelessWidget {
  const ElsaAthleteRow({
    super.key,
    required this.name,
    required this.detail,
    this.image,
    this.action,
    this.onTap,
  });

  final String name;
  final String detail;
  final ImageProvider? image;
  final Widget? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space2),
      child: Row(
        children: [
          Expanded(
            child: ElsaPressable(
              onTap: onTap,
              dimWhenDisabled: false,
              isButton: onTap != null,
              semanticLabel: '$name, $detail',
              builder: (context, _) => ExcludeSemantics(
                child: Row(
                  children: [
                    ElsaPersonPhoto.large(name: name, image: image),
                    const SizedBox(width: ElsaSpace.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: t.titleMd,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (detail.isNotEmpty) ...[
                            const SizedBox(height: ElsaSpace.space0_5),
                            Text(
                              detail,
                              style: t.bodySm.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: ElsaSpace.space3),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Comentario (propuesto: Penpot no trae la lista). Avatar 24, nombre y
/// momento, y el texto debajo; con [sending] se ve atenuado.
class ElsaCommentTile extends StatelessWidget {
  const ElsaCommentTile({
    super.key,
    required this.name,
    required this.detail,
    required this.text,
    this.image,
    this.sending = false,
    this.onAuthor,
    this.actionLabel,
    this.onAction,
  });

  final String name;
  final String detail;
  final String text;
  final ImageProvider? image;
  final bool sending;
  final VoidCallback? onAuthor;

  /// «Eliminar», en los míos.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: sending ? ElsaOpacity.disabled : 1,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ElsaAuthorHeader(
                name: name,
                detail: detail,
                image: image,
                onTap: onAuthor,
              ),
            ),
            if (actionLabel != null)
              ElsaButton(
                label: actionLabel!,
                variant: ElsaButtonVariant.text,
                onPressed: onAction,
              ),
          ],
        ),
        const SizedBox(height: ElsaSpace.space1),
        Padding(
          padding: const EdgeInsets.only(
            left: ElsaSize.iconLg + ElsaSpace.space2,
          ),
          child: Text(text, style: context.elsaText.bodySm),
        ),
      ],
    ),
  );
}

/// Final de una lista con páginas (propuesto): esqueleto al cargar más, o un
/// mensaje con «Reintentar», o el aviso de que no hay más.
class ElsaListFooter extends StatelessWidget {
  const ElsaListFooter.loading({super.key})
    : message = null,
      actionLabel = null,
      onAction = null;

  const ElsaListFooter.message({
    super.key,
    required String this.message,
    this.actionLabel,
    this.onAction,
  });

  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final m = message;
    if (m == null) return const ElsaSkeletonListItem();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space2),
      child: Column(
        children: [
          Text(
            m,
            textAlign: TextAlign.center,
            style: context.elsaText.bodySm.copyWith(
              color: context.elsaColors.textSecondary,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            ElsaButton(
              label: actionLabel!,
              variant: ElsaButtonVariant.outlineNeutralMd,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

/// Final de una lista por páginas: al construirse pide la siguiente una vez.
/// Dale una `key` con el cursor para que cada página lo vuelva a pedir.
class ElsaLoadMore extends StatefulWidget {
  const ElsaLoadMore({super.key, required this.onVisible});

  final VoidCallback onVisible;

  @override
  State<ElsaLoadMore> createState() => _ElsaLoadMoreState();
}

class _ElsaLoadMoreState extends State<ElsaLoadMore> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onVisible();
    });
  }

  @override
  Widget build(BuildContext context) => const ElsaListFooter.loading();
}
