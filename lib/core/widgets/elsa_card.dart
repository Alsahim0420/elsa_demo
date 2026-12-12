import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_button.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';
import 'elsa_progress.dart';

/// Card base (sección 05): fondo `bg.surface`, radio 10, sin sombra.
/// Si es pulsable, al presionar pasa a `bg.surface-raised`.
class ElsaCard extends StatelessWidget {
  const ElsaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ElsaSpace.space3),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    Widget box(Color color) => AnimatedContainer(
      duration: ElsaMotion.instant,
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(color: color, borderRadius: ElsaRadius.mdAll),
      child: child,
    );

    if (onTap == null) return box(c.bgSurface);
    return ElsaPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      builder: (context, states) => box(
        states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered)
            ? c.bgSurfaceRaised
            : c.bgSurface,
      ),
    );
  }
}

/// `Componentes / Card / InfoCard` (banner informativo).
///
/// Padding 8 × 12, separación 12. Ilustración de 40 (por defecto, un marco
/// con borde `border.chip` y radio 10), título 16/600, texto 14/400 y
/// enlace `link-arrow`.
class ElsaInfoCard extends StatelessWidget {
  const ElsaInfoCard({
    super.key,
    required this.title,
    this.body,
    this.illustration,
    this.actionLabel,
    this.onAction,
    this.onTap,
  });

  final String title;

  /// Sin texto, solo título y acción (p. ej. «Sincroniza tus salidas
  /// automáticamente.» en ACT-007).
  final String? body;

  /// Toda la card es el botón (p. ej. «Entrada · Primeros pasos n / 8»).
  final VoidCallback? onTap;

  /// Widget de 40 × 40.
  final Widget? illustration;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space3,
        vertical: ElsaSpace.space2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox.square(
            dimension: ElsaSize.iconXl,
            child:
                illustration ??
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: ElsaRadius.mdAll,
                    border: Border.all(
                      color: c.borderChip,
                      width: ElsaBorderWidth.defaultWidth,
                    ),
                  ),
                ),
          ),
          const SizedBox(width: ElsaSpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.titleMd),
                if (body != null) ...[
                  const SizedBox(height: ElsaSpace.space2),
                  Text(body!, style: t.bodySm),
                ],
                if (actionLabel != null) ...[
                  const SizedBox(height: ElsaSpace.space2),
                  ElsaLinkArrow(label: actionLabel!, onPressed: onAction),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// `Componentes / Card / CtaCard` (llamada a la acción).
///
/// Padding 12, separación 12. Fila: círculo 42 `bg.selected` con icono 24 +
/// título `title.section` y texto 14/400 (separación 8). Debajo, botón
/// `primary.sm` a ancho completo.
class ElsaCtaCard extends StatelessWidget {
  const ElsaCtaCard({
    super.key,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.icon = ElsaIcons.bicycle,
  });

  final String title;
  final String body;

  /// Sin ella la tarjeta solo informa (beneficio bloqueado, CLUB-034).
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: c.bgSelected,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: ElsaSize.iconLg, color: c.textPrimary),
              ),
              const SizedBox(width: ElsaSpace.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.titleSection),
                    const SizedBox(height: ElsaSpace.space2),
                    Text(body, style: t.bodySm),
                  ],
                ),
              ),
            ],
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: ElsaSpace.space3),
            ElsaButton(
              label: actionLabel!,
              onPressed: onAction,
              variant: ElsaButtonVariant.primarySm,
              expand: true,
            ),
          ],
        ],
      ),
    );
  }
}

/// `Componentes / Card / Opción seleccionable` (sin seleccionar, seleccionada).
///
/// Padding 8 × 12, radio 10, título 16/600 + texto 14/400 (separación 8).
/// Seleccionada: fondo `bg.selected` y borde 1 `border.brand`.
class ElsaSelectableCard extends StatelessWidget {
  const ElsaSelectableCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.body,
    this.minHeight = 0,
  });

  final String title;
  final String? body;
  final bool selected;
  final VoidCallback? onTap;

  /// Alto mínimo (104 en FEED-014, para que las opciones midan igual).
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final duration = ElsaMotion.durationOf(context, ElsaMotion.fast);

    return ElsaPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: title,
      builder: (context, states) {
        final hover =
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.hovered);
        return AnimatedContainer(
          duration: duration,
          width: double.infinity,
          constraints: BoxConstraints(minHeight: minHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: ElsaSpace.space3,
            vertical: ElsaSpace.space2,
          ),
          decoration: BoxDecoration(
            color: selected
                ? c.bgSelected
                : (hover ? c.bgSurfaceRaised : c.bgSurface),
            borderRadius: ElsaRadius.mdAll,
            border: Border.all(
              color: selected ? c.borderBrand : const Color(0x00000000),
              width: ElsaBorderWidth.defaultWidth,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: Text(title, style: t.titleMd)),
              if (body != null) ...[
                const SizedBox(height: ElsaSpace.space2),
                Text(body!, style: t.bodySm),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// `Opción · con miniatura` (Penpot · 02 Onboarding, tarjetas de objetivo
/// del asistente).
///
/// Padding 12, separación 12, radio 10. Miniatura 72 radio 4 (sin imagen:
/// `bg.surface-third`), título 14/700 y texto opcional 14/400
/// `text.secondary` (separación 4). Sin seleccionar: fondo
/// `bg.surface-raised`. Seleccionada: fondo `bg.selected` y borde 1
/// `border.brand`.
class ElsaSelectableMediaCard extends StatelessWidget {
  const ElsaSelectableMediaCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.body,
    this.image,
  });

  final String title;
  final String? body;
  final ImageProvider? image;
  final bool selected;
  final VoidCallback? onTap;

  static const double _thumb = 72;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final duration = ElsaMotion.durationOf(context, ElsaMotion.fast);

    return ElsaPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: body == null ? title : '$title. $body',
      builder: (context, states) {
        final hover =
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.hovered);
        return AnimatedContainer(
          duration: duration,
          width: double.infinity,
          padding: const EdgeInsets.all(ElsaSpace.space3),
          decoration: BoxDecoration(
            color: selected
                ? c.bgSelected
                : (hover ? c.bgSurfaceThird : c.bgSurfaceRaised),
            borderRadius: ElsaRadius.mdAll,
            border: Border.all(
              color: selected ? c.borderBrand : const Color(0x00000000),
              width: ElsaBorderWidth.defaultWidth,
            ),
          ),
          child: ExcludeSemantics(
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: ElsaRadius.xsAll,
                  child: SizedBox.square(
                    dimension: _thumb,
                    child: image == null
                        ? ColoredBox(color: c.bgSurfaceThird)
                        : Image(image: image!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: ElsaSpace.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: t.bodySmBold),
                      if (body != null) ...[
                        const SizedBox(height: ElsaSpace.space1),
                        Text(
                          body!,
                          style: t.bodySm.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// `Componentes / Card / Tarjeta comparativa Free y Premium`.
///
/// Card (padding 8 × 12) con título 16/600 y una [ElsaBenefitList]. En la
/// UI el plan de pago se llama «ELSA Pro», nunca «Premium».
class ElsaComparisonCard extends StatelessWidget {
  const ElsaComparisonCard({
    super.key,
    required this.title,
    required this.items,
  });

  final String title;
  final List<ElsaBenefit> items;

  @override
  Widget build(BuildContext context) {
    return ElsaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space3,
        vertical: ElsaSpace.space2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.elsaText.titleMd),
          const SizedBox(height: ElsaSpace.space2),
          ElsaBenefitList(items: items),
        ],
      ),
    );
  }
}

/// Paso de la [ElsaGettingStartedCard].
class ElsaGettingStartedStep {
  const ElsaGettingStartedStep({
    required this.label,
    this.done = false,
    this.onTap,
  });

  final String label;
  final bool done;
  final VoidCallback? onTap;
}

/// `Componentes / Card / Tarjeta de primeros pasos` (desplegada, plegada).
///
/// Card con padding 12 y separación 12. Cabecera: «Primeros pasos» 16/600 +
/// contador 14/600 `text.secondary`, y acciones (plegar 16 y ocultar 16,
/// separación 12). Cada paso es una fila de 44 (padding 6, separación 12):
/// círculo 32 (`bg.surface-third` pendiente, verde completado) con check,
/// texto 14/700 y CaretRight 16 `text.secondary`.
class ElsaGettingStartedCard extends StatelessWidget {
  const ElsaGettingStartedCard({
    super.key,
    required this.steps,
    required this.expanded,
    required this.onToggleExpanded,
    this.onHide,
    this.title = 'Primeros pasos',
  });

  final List<ElsaGettingStartedStep> steps;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final VoidCallback? onHide;
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final done = steps.where((s) => s.done).length;
    final duration = ElsaMotion.durationOf(context, ElsaMotion.normal);

    return ElsaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 20,
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: t.titleMd,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: ElsaSpace.space2),
                Text(
                  '$done/${steps.length}',
                  style: t.bodySmSemibold.copyWith(color: c.textSecondary),
                  semanticsLabel: '$done de ${steps.length} completados',
                ),
                const Spacer(),
                ElsaPressable(
                  onTap: onToggleExpanded,
                  semanticLabel: expanded
                      ? 'Plegar primeros pasos'
                      : 'Desplegar primeros pasos',
                  borderRadius: ElsaRadius.xsAll,
                  builder: (context, _) => Icon(
                    expanded ? ElsaIcons.caretUp : ElsaIcons.caretDown,
                    size: ElsaSize.iconSm,
                    color: c.textPrimary,
                  ),
                ),
                if (onHide != null) ...[
                  const SizedBox(width: ElsaSpace.space3),
                  ElsaPressable(
                    onTap: onHide,
                    semanticLabel: 'Ocultar primeros pasos',
                    borderRadius: ElsaRadius.xsAll,
                    builder: (context, _) => Icon(
                      ElsaIcons.x,
                      size: ElsaSize.iconSm,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          AnimatedSize(
            duration: duration,
            curve: ElsaMotion.standard,
            alignment: Alignment.topCenter,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.only(top: ElsaSpace.space3),
                    child: Column(
                      children: [
                        for (final step in steps)
                          _GettingStartedRow(step: step),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _GettingStartedRow extends StatelessWidget {
  const _GettingStartedRow({required this.step});

  final ElsaGettingStartedStep step;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaPressable(
      onTap: step.onTap,
      dimWhenDisabled: false,
      semanticLabel: '${step.label}${step.done ? ', completado' : ''}',
      builder: (context, _) => SizedBox(
        height: ElsaSize.touch,
        child: Row(
          children: [
            Container(
              width: ElsaSize.controlSm,
              height: ElsaSize.controlSm,
              decoration: BoxDecoration(
                color: step.done ? c.bgBrand : c.bgSurfaceThird,
                shape: BoxShape.circle,
              ),
              child: Icon(
                ElsaIcons.check,
                size: 19.2,
                color: step.done ? c.textOnBrand : c.textPrimary,
              ),
            ),
            const SizedBox(width: ElsaSpace.space3),
            Expanded(
              child: ExcludeSemantics(
                child: Text(step.label, style: t.bodySmBold),
              ),
            ),
            const SizedBox(width: ElsaSpace.space3),
            Icon(
              ElsaIcons.caretRight,
              size: ElsaSize.iconSm,
              color: c.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Fila con imagen (INI-002, «Próximo evento con tu comunidad»): card
/// `bg.surface` con padding 12, miniatura de 72 (radio 4, sin imagen
/// `bg.surface-third`), título `title.md` y texto `body.sm`
/// `text.secondary` (separación 4) y CaretRight de 18 al final. Sin
/// [thumbnail] es la fila de «Actividades planeadas» (padding 16).
class ElsaMediaRow extends StatelessWidget {
  const ElsaMediaRow({
    super.key,
    required this.title,
    this.body,
    this.image,
    this.thumbnail = true,
    this.onTap,
  });

  final String title;
  final String? body;
  final ImageProvider? image;

  /// Muestra la miniatura de 72.
  final bool thumbnail;
  final VoidCallback? onTap;

  static const double _thumb = 72;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaCard(
      onTap: onTap,
      padding: EdgeInsets.all(thumbnail ? ElsaSpace.space3 : ElsaSpace.space4),
      semanticLabel: body == null ? title : '$title. $body',
      child: ExcludeSemantics(
        child: Row(
          children: [
            if (thumbnail) ...[
              ClipRRect(
                borderRadius: ElsaRadius.xsAll,
                child: SizedBox.square(
                  dimension: _thumb,
                  child: image == null
                      ? ColoredBox(color: c.bgSurfaceThird)
                      : Image(image: image!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: ElsaSpace.space4),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleMd),
                  if (body != null) ...[
                    const SizedBox(height: ElsaSpace.space1),
                    Text(
                      body!,
                      style: t.bodySm.copyWith(color: c.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: ElsaSpace.space2),
            Icon(
              ElsaIcons.caretRight,
              size: ElsaSize.iconMd,
              color: c.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
